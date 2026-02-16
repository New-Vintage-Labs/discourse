# WinePro Settings Baseline (Phase 0)

Date: February 16, 2026
Applies to: staging and production

## 1. Authentication
- `enable_local_logins=true`
- `enable_google_oauth2_logins=true`
- `google_oauth2_client_id=<secret>`
- `google_oauth2_client_secret=<secret>`
- `microsoft_auth_enabled=true`
- `microsoft_auth_client_id=<secret>`
- `microsoft_auth_client_secret=<secret>`
- `microsoft_auth_tenant_id=common` (or tenant-specific value)

## 2. DM and Chat Gating
- `personal_message_enabled_groups=1|2|11`
- `direct_message_enabled_groups=11`
- `chat_allowed_messages_for_trust_level_0=20`
- `max_mentions_per_chat_message=5`
- `max_personal_messages_per_day=20`

## 3. New-user Anti-abuse Limits
- `newuser_max_links=2`
- `newuser_max_embedded_media=1`
- `newuser_max_attachments=0`
- `rate_limit_create_post=5`
- `rate_limit_new_user_create_post=30`
- `max_logins_per_ip_per_hour=30`
- `max_logins_per_ip_per_minute=6`

## 4. Security Baseline
- `content_security_policy=true`
- `content_security_policy_report_only=false`

## 5. Backup Baseline
- `enable_backups=true`
- `backup_frequency=1`
- `maximum_backups=14`
- `backup_with_uploads=true`
- `backup_location=<local|s3>`
- `s3_backup_bucket=<bucket/path if s3>`

## 6. Subscriptions and Webhook Baseline
- `discourse_subscriptions_enabled=true`
- `discourse_subscriptions_secret_key=<secret>`
- `discourse_subscriptions_webhook_secret=<secret>`

## 7. Theme and Component Snapshot
- Active theme: `<theme name/id>`
- Active components: `<component list>`
- Snapshot date: `<yyyy-mm-dd>`
- Snapshot owner: `<name>`

## 8. Change Control Rule
- Any baseline value change requires:
  - pull request reference,
  - release checklist update,
  - staging verification evidence.
