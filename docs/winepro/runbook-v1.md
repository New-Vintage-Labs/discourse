# WinePro Runbook v1

Date: February 16, 2026
Applies to: WinePro staging and production

## 1. Environment Topology
- Deployment model: Discourse Docker.
- Required environments:
  - Staging: internal validation, smoke checks, restore drills.
  - Production: customer-facing environment.
- Domain ownership and DNS:
  - Staging FQDN: `<staging-domain>`.
  - Production FQDN: `<production-domain>`.
  - DNS owner: `<team/person>`.

## 2. Ownership and On-call
- Product owner: `<name>`.
- Technical owner: `<name>`.
- Primary on-call: `<name>`.
- Secondary on-call: `<name>`.
- Incident escalation channel: `<channel>`.

## 3. Secrets and Access
- Secrets must not be committed to git.
- Required secrets:
  - Stripe: secret key, webhook secret.
  - OAuth: Google and Microsoft client credentials.
  - SMTP credentials.
- Rotation cadence:
  - Stripe/OAuth/SMTP credentials every 90 days or incident-driven.
- Access policy:
  - Least privilege.
  - Audit changes to admin credentials.

## 4. Deploy Process
1. Merge approved changes to target branch in this fork.
2. Deploy to staging.
3. Execute staging smoke test checklist (`docs/winepro/release-checklist.md`).
4. Capture evidence and sign-off.
5. Promote identical commit to production.
6. Execute post-production verification checklist.

## 5. Backup and Restore Operations
- Baseline backup settings:
  - `enable_backups=true`.
  - `backup_frequency=1` (daily).
  - `maximum_backups=14`.
  - `backup_with_uploads=true`.
- Storage location:
  - `<local|s3>`.
  - Bucket/path (if S3): `<bucket/path>`.

### Restore Procedure (Discourse CLI)
- Enable restore:
  - `script/discourse enable_restore`
- List candidate backups:
  - `script/discourse restore`
- Run restore:
  - `script/discourse restore <backup-filename>`
- Disable restore after completion:
  - `script/discourse disable_restore`

### Staging Restore Drill Log
- Drill date: `<yyyy-mm-dd>`
- Operator: `<name>`
- Backup file restored: `<filename>`
- Outcome checks:
  - Application boot: `<pass/fail>`
  - Admin login: `<pass/fail>`
  - Sample topic integrity: `<pass/fail>`
  - Attachments/uploads integrity: `<pass/fail>`
- Notes:
  - `<details>`

## 6. Incident Response Basics
- Severity labels:
  - Sev1: full outage, major data integrity/security incident.
  - Sev2: core workflow degraded (login, posting, billing webhook delays).
  - Sev3: non-critical degradations.
- First response targets:
  - Sev1: acknowledge in 15 minutes.
  - Sev2: acknowledge in 30 minutes.
- Incident minimum actions:
  - Triage scope and user impact.
  - Stabilize service.
  - Preserve logs and event evidence.
  - Communicate status updates.
  - Execute post-incident review.

## 7. Environment Provisioning Status
- Staging host provisioned: `<pending|complete>`
- Production host provisioned: `<pending|complete>`
- DNS routed: `<pending|complete>`
- TLS validated: `<pending|complete>`
- Last updated: `<yyyy-mm-dd>`
