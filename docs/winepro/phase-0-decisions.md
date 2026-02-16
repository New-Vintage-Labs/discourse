# WinePro Phase 0 Decisions

Date: February 16, 2026
Owner: New Vintage Labs (working)
Scope: Phase 0 only

## Product Scope Decision
- Decision: Build a single WinePro community product on one domain with one brand and one policy set.
- In scope for Phases 0-3: single-community delivery on Discourse.
- Out of scope for Phases 0-3: multi-tenant control plane, tenant isolation model, tenant billing orchestration.
- Revisit triggers:
  - Two or more paying organizations request separate branded private communities on separate domains.
  - Embedded in-product community UX cannot be delivered with Discourse themes/components.
  - Extension ecosystem requirements exceed webhook/API integrations.

## Billing and Entitlements Decision
- Decision for Phases 1-3: `discourse-subscriptions` with group-based access controls.
- Payment processor: Stripe.
- Entitlement enforcement: Discourse group membership mapped to category/chat permissions.
- Stripe-hosted surfaces preference: Stripe Checkout plus Stripe Customer Portal.
- Migration compatibility requirement:
  - Keep a stable mapping from Stripe plan identifiers to Discourse groups.
  - Preserve compatibility with a future external membership service.

## Membership Model Decision
- Free tier:
  - Access to core discussions.
  - Limited DM/chat ability via trust-level and rate-limit controls.
- Paid tier:
  - Access to paid categories and paid chat channels.
- Trial policy at launch:
  - No free trial.
  - Free tier acts as evaluation path.

## Cancellation, Past Due, Refund Policies
- Cancellation:
  - Cancel at period end.
  - Paid access remains until current billing period ends.
- Past due:
  - Seven-day grace period.
  - Primary enforcement by Stripe dunning settings.
- Refunds:
  - First paid subscription: full refund allowed within seven days of initial charge.
  - Renewal charges: no guaranteed refunds.
  - Refund requires cancellation and immediate paid access revocation.

## Identity and Community Policy Decision
- Identity stance:
  - Display name allowed.
  - Required profile fields for onboarding: role, company type, region.
- Community policy set:
  - Code of conduct required.
  - Moderation policy required.
  - Escalation path required for moderation disputes/incidents.

## Security and Delivery Decisions Locked in Phase 0
- Content Security Policy stays enabled (`content_security_policy=true`).
- No Discourse admin API keys in browser-delivered code.
- SPF, DKIM, and DMARC are required before production launch.
- Stripe webhook signatures are required and verified.
- Stripe webhook processing must be idempotent and retry-safe.
- Backups are required, and at least one restore drill must be completed in staging.

## Deployment and Change Management Decisions
- Deploy model: official Discourse Docker for staging and production.
- Source of truth for runbooks/checklists: repository docs under `docs/winepro/`.
- Release path: staging -> smoke checks -> production promotion.
- Config/theme changes must be tracked with release evidence.
