# WinePro Security and Deliverability Checklist

Date: February 16, 2026

## 1. Email Deliverability (Required)
- [ ] SPF record exists for sending domain.
- [ ] DKIM key configured and passing.
- [ ] DMARC record set to `p=none` for Phase 0.
- [ ] DMARC aggregate reports monitored.
- [ ] Transactional email test confirms authentication alignment.

## 2. Content Security and Browser Safety
- [ ] `content_security_policy=true`.
- [ ] No theme/plugin changes disable CSP.
- [ ] Any CSP extension entries are documented and justified.

## 3. Secrets and Credentials
- [ ] No credentials in repository history.
- [ ] Stripe secrets stored in secure environment variables.
- [ ] OAuth secrets stored in secure environment variables.
- [ ] SMTP credentials stored in secure environment variables.
- [ ] Rotation process and owner documented.

## 4. Stripe Webhook Security
- [ ] `discourse_subscriptions_webhook_secret` configured.
- [ ] Signature verification tested with valid/invalid signatures.
- [ ] Duplicate event replay validated as idempotent.
- [ ] Failed event retry path validated.

## 5. Platform Security Guardrails
- [ ] No Discourse admin tokens exposed to browser code.
- [ ] API mediation rule documented for future custom integrations.
- [ ] Admin role access limited to approved operators.

## 6. Abuse and Rate-Limit Baseline
- [ ] Login/signup rate limits set.
- [ ] Posting rate limits set.
- [ ] DM/chat limits set for new users.
- [ ] Search rate limit baseline set.

## 7. Verification Record
- Verification date: `<yyyy-mm-dd>`
- Verified by: `<name>`
- Evidence links: `<link/path>`
