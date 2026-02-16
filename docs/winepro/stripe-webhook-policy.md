# Stripe Webhook Policy (Phase 0)

Date: February 16, 2026

## 1. Endpoint and Trust Model
- Endpoint: `POST /s/hooks`.
- Signature validation is mandatory using `discourse_subscriptions_webhook_secret`.
- Redirect success pages are not treated as source-of-truth for entitlements.

## 2. Event Handling Scope
- Required event types in Phase 0:
  - `checkout.session.completed`
  - `customer.subscription.updated`
  - `customer.subscription.deleted`
- Unsupported event types are accepted with no-op behavior.

## 3. Idempotency and Replay Safety
- The plugin persists inbound events in `discourse_subscriptions_webhook_events`.
- `stripe_event_id` is unique.
- Processing states:
  - `processing`
  - `completed`
  - `failed`
- Duplicate deliveries for `completed` and `processing` events return `200` with no side effects.
- Failed events may be re-processed on subsequent delivery of the same Stripe event id.

## 4. Entitlement Mapping Rules
- Stripe plan metadata `group_name` maps to Discourse groups.
- Group membership grants/revokes access to gated categories/channels.
- Cancellation behavior remains period-end unless explicit refund flow requires immediate revocation.

## 5. Retry and Reconciliation
- Stripe retries failed deliveries.
- Operational response for repeated failures:
  - inspect application logs,
  - inspect webhook event ledger rows with `status=failed`,
  - replay event from Stripe dashboard after corrective action.
- Recommended daily reconciliation (Phase 1+): compare Stripe subscription state to Discourse entitlement state.

## 6. Verification Checklist
- [ ] Valid signature event accepted.
- [ ] Invalid signature event rejected.
- [ ] Duplicate replay produces no duplicate entitlements.
- [ ] Failed event can transition to successful processing on retry.
