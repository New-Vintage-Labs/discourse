# WinePro Phase 0 Exit Report

Date: February 16, 2026
Status: In progress

## 1. Exit Criteria Mapping

### 1.1 Strategic decisions documented
- Status: Complete
- Evidence:
  - `docs/winepro/phase-0-decisions.md`

### 1.2 SPF, DKIM, DMARC configured and validated
- Status: Pending environment execution
- Evidence slots:
  - SPF validation output: `<link/path>`
  - DKIM validation output: `<link/path>`
  - DMARC DNS record snapshot: `<link/path>`

### 1.3 Webhook signature verification and idempotency policy
- Status: Complete in code, pending staging evidence
- Evidence:
  - Webhook controller changes:
    - `plugins/discourse-subscriptions/app/controllers/discourse_subscriptions/hooks_controller.rb`
  - Webhook ledger model:
    - `plugins/discourse-subscriptions/app/models/discourse_subscriptions/webhook_event.rb`
  - Webhook/migration schema:
    - `plugins/discourse-subscriptions/db/migrate/20260216000000_create_webhook_events.rb`
    - `plugins/discourse-subscriptions/db/migrate/20260216000001_add_unique_index_to_subscriptions_external_id.rb`
  - Request specs:
    - `plugins/discourse-subscriptions/spec/requests/hooks_controller_spec.rb`

### 1.4 Restore drill completed successfully
- Status: Pending staging environment execution
- Evidence slots:
  - Command log: `<link/path>`
  - Drill checklist: `<link/path>`
  - Validation screenshots/output: `<link/path>`

## 2. Additional Deliverables
- Runbook v1:
  - `docs/winepro/runbook-v1.md`
- Release checklist:
  - `docs/winepro/release-checklist.md`
- Security and deliverability checklist:
  - `docs/winepro/security-deliverability-checklist.md`
- Settings baseline:
  - `docs/winepro/settings-baseline.md`
- Stripe webhook policy:
  - `docs/winepro/stripe-webhook-policy.md`

## 3. Operational Items Requiring External Execution
- Provision and validate staging host.
- Provision and validate production host.
- Configure DNS and TLS for both domains.
- Run and record staging restore drill.
- Validate deliverability records in live DNS.

## 4. Sign-off
- Product sign-off: `<name/date>`
- Engineering sign-off: `<name/date>`
- Operations sign-off: `<name/date>`
