# frozen_string_literal: true

module DiscourseSubscriptions
  class HooksController < ::ApplicationController
    include DiscourseSubscriptions::Group
    include DiscourseSubscriptions::Stripe

    WebhookProcessingError = Class.new(StandardError)
    HANDLED_EVENT_TYPES = %w[
      checkout.session.completed
      customer.subscription.updated
      customer.subscription.deleted
    ].freeze

    requires_plugin PLUGIN_NAME

    layout false

    before_action :set_api_key
    skip_before_action :check_xhr
    skip_before_action :redirect_to_login_if_required
    skip_before_action :verify_authenticity_token, only: [:create]

    def create
      payload = request.body.read
      event = construct_event(payload)
      return if performed?

      return head :ok unless HANDLED_EVENT_TYPES.include?(event[:type])

      webhook_event = begin_webhook_processing(event)
      return head :ok if webhook_event.nil?

      begin
        process_event(event)
        finish_webhook_processing(webhook_event, status: "completed")
        head :ok
      rescue WebhookProcessingError => e
        finish_webhook_processing(webhook_event, status: "failed", last_error: e.message)
        render_json_error e.message
      rescue StandardError => e
        finish_webhook_processing(webhook_event, status: "failed", last_error: e.message)
        raise
      end
    end

    private

    def construct_event(payload)
      sig_header = request.env["HTTP_STRIPE_SIGNATURE"]
      webhook_secret = SiteSetting.discourse_subscriptions_webhook_secret

      ::Stripe::Webhook.construct_event(payload, sig_header, webhook_secret)
    rescue JSON::ParserError => e
      render_json_error e.message
      nil
    rescue ::Stripe::SignatureVerificationError => e
      render_json_error e.message
      nil
    end

    def begin_webhook_processing(event)
      event_id = event[:id]
      if event_id.blank?
        raise WebhookProcessingError, I18n.t("discourse_subscriptions.webhook_errors.event_id_not_found")
      end

      WebhookEvent.create!(
        stripe_event_id: event_id,
        event_type: event[:type],
        status: "processing",
      )
    rescue ActiveRecord::RecordNotUnique
      webhook_event = WebhookEvent.find_by(stripe_event_id: event_id)
      return nil if webhook_event.nil?

      duplicate_or_in_progress = false
      webhook_event.with_lock do
        duplicate_or_in_progress = webhook_event.status.in?(%w[completed processing])
        next if duplicate_or_in_progress

        webhook_event.update!(
          event_type: event[:type],
          status: "processing",
          processed_at: nil,
          last_error: nil,
        )
      end

      return nil if duplicate_or_in_progress

      webhook_event
    end

    def finish_webhook_processing(webhook_event, status:, last_error: nil)
      webhook_event.update!(
        status: status,
        last_error: last_error,
        processed_at: status == "completed" ? Time.zone.now : nil,
      )
    end

    def process_event(event)
      case event[:type]
      when "checkout.session.completed"
        process_checkout_session_completed(event[:data][:object])
      when "customer.subscription.updated"
        process_subscription_updated(event[:data][:object])
      when "customer.subscription.deleted"
        process_subscription_deleted(event[:data][:object])
      end
    end

    def process_checkout_session_completed(checkout_session)
      if SiteSetting.discourse_subscriptions_enable_verbose_logging
        Rails.logger.warn("checkout.session.completed data: #{checkout_session}")
      end

      return if checkout_session[:status] != "complete"

      email = checkout_session[:customer_email]
      raise WebhookProcessingError, I18n.t("discourse_subscriptions.webhook_errors.email_not_found") if email.blank?

      customer_id =
        if checkout_session[:customer].nil?
          ::Stripe::Customer.create({ email: email })[:id]
        else
          checkout_session[:customer]
        end

      if SiteSetting.discourse_subscriptions_enable_verbose_logging
        Rails.logger.warn("Looking up user with email: #{email}")
      end

      user = ::User.find_by_username_or_email(email)
      raise WebhookProcessingError, I18n.t("discourse_subscriptions.webhook_errors.user_not_found") if user.nil?

      discourse_customer = Customer.find_or_initialize_by(user_id: user.id, customer_id: customer_id)
      discourse_customer.save! if discourse_customer.new_record?

      subscription_id = checkout_session[:subscription]
      if subscription_id.present?
        Subscription.find_or_create_by!(customer_id: discourse_customer.id, external_id: subscription_id)
      end

      line_items = ::Stripe::Checkout::Session.list_line_items(checkout_session[:id], { limit: 1 })
      item = line_items[:data].first
      raise WebhookProcessingError, I18n.t("discourse_subscriptions.webhook_errors.line_item_not_found") if item.nil?

      group = plan_group(item[:price])
      group.add(user) unless group.nil?

      if SiteSetting.discourse_subscriptions_enable_verbose_logging
        Rails.logger.warn("Line item with group name meta data: #{item[:price]}")
        if group.nil?
          Rails.logger.warn("Group not found or not listed in metadata!")
        else
          Rails.logger.warn("Group: #{group.name}")
        end
      end

      discourse_customer.update!(product_id: item[:price][:product])

      if subscription_id.present?
        ::Stripe::Subscription.update(
          subscription_id,
          { metadata: { user_id: user.id, username: user.username } },
        )
      end
    end

    def process_subscription_updated(subscription)
      status = subscription[:status]
      return unless %w[complete active].include?(status)

      customer = find_customer(subscription[:customer], subscription[:plan][:product])
      raise WebhookProcessingError, I18n.t("discourse_subscriptions.customer_not_found") if customer.nil?

      update_status(customer.id, subscription[:id], status)

      user = ::User.find_by(id: customer.user_id)
      raise WebhookProcessingError, I18n.t("discourse_subscriptions.webhook_errors.user_not_found") if user.nil?

      if group = plan_group(subscription[:plan])
        group.add(user)
      end
    end

    def process_subscription_deleted(subscription)
      customer = find_customer(subscription[:customer], subscription[:plan][:product], include_canceled: true)
      raise WebhookProcessingError, I18n.t("discourse_subscriptions.customer_not_found") if customer.nil?

      update_status(customer.id, subscription[:id], subscription[:status])

      user = ::User.find_by(id: customer.user_id)
      raise WebhookProcessingError, I18n.t("discourse_subscriptions.webhook_errors.user_not_found") if user.nil?

      if group = plan_group(subscription[:plan])
        group.remove(user)
      end
    end

    def update_status(customer_id, subscription_id, status)
      discourse_subscription =
        Subscription.find_by(customer_id: customer_id, external_id: subscription_id)
      discourse_subscription.update(status: status) if discourse_subscription && discourse_subscription.status != status
    end

    def find_customer(customer_id, product_id, include_canceled: false)
      scope = Customer.joins(:subscriptions).where(customer_id: customer_id, product_id: product_id)
      unless include_canceled
        scope =
          scope.where(
            Subscription.arel_table[:status].eq(nil).or(
              Subscription.arel_table[:status].not_eq("canceled"),
            ),
          )
      end

      scope.first
    end
  end
end
