# frozen_string_literal: true

Fabricator(:webhook_event, from: "DiscourseSubscriptions::WebhookEvent") do
  stripe_event_id { sequence(:stripe_event_id) { |i| "evt_#{i}" } }
  event_type "checkout.session.completed"
  status "completed"
end
