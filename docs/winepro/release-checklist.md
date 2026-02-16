# WinePro Release Checklist

Date: February 16, 2026

## 1. Pre-release (Staging)
- [ ] Target commit identified and tagged in release notes.
- [ ] Database migrations reviewed.
- [ ] Plugin compatibility checked.
- [ ] Theme/component versions documented.
- [ ] Site settings diff captured.

## 2. Staging Smoke Tests
- [ ] Authentication:
  - [ ] Email/password login works.
  - [ ] Google login works.
  - [ ] Microsoft login works.
- [ ] Core community workflows:
  - [ ] Create topic.
  - [ ] Reply to topic.
  - [ ] Search finds expected content.
- [ ] Messaging and chat safety controls:
  - [ ] DM gating enforced by trust level.
  - [ ] Chat message limits for new users enforced.
  - [ ] Link/image limits for new users enforced.
- [ ] Stripe webhook tests:
  - [ ] Valid signature event accepted.
  - [ ] Invalid signature rejected.
  - [ ] Duplicate event replay does not duplicate entitlements.
- [ ] Backup/restore readiness:
  - [ ] Recent backup exists.
  - [ ] Restore procedure validated in runbook.

## 3. Production Promotion
- [ ] Staging sign-off recorded.
- [ ] Exact commit promoted to production.
- [ ] Production migration completed.
- [ ] Production health checks pass.

## 4. Post-release Verification
- [ ] Error logs checked.
- [ ] Background jobs healthy.
- [ ] Webhook deliveries healthy.
- [ ] Login/sign-up funnel healthy.
- [ ] No regression in category/chat permissions.

## 5. Release Evidence
- Release date: `<yyyy-mm-dd>`
- Commit SHA: `<sha>`
- Approved by: `<name>`
- Smoke test evidence link: `<link/path>`
- Production verification evidence link: `<link/path>`
