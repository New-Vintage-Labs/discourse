# frozen_string_literal: true

module DiscourseSubscriptions
  class WebhookEvent < ActiveRecord::Base
    self.table_name = "discourse_subscriptions_webhook_events"

    validates :stripe_event_id, presence: true, uniqueness: true
    validates :event_type, presence: true
    validates :status, presence: true
  end
end
