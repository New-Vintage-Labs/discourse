# frozen_string_literal: true

class CreateWebhookEvents < ActiveRecord::Migration[7.1]
  def change
    create_table :discourse_subscriptions_webhook_events do |t|
      t.string :stripe_event_id, null: false
      t.string :event_type, null: false
      t.string :status, null: false, default: "processing"
      t.datetime :processed_at
      t.text :last_error

      t.timestamps
    end

    add_index :discourse_subscriptions_webhook_events,
              :stripe_event_id,
              unique: true,
              name: "idx_ds_webhook_events_on_stripe_event_id"
    add_index :discourse_subscriptions_webhook_events,
              :status,
              name: "idx_ds_webhook_events_on_status"
  end
end
