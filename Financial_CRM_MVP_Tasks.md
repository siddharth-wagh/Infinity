# 📅 Financial CRM MVP – Day-by-Day Task Plan

Target launch: **25 August 2025 (IST)**

## Sunday, 10 August
- Kickoff, repos & environments (Flutter + Backend)
- Decide DB (Firestore or MongoDB) & storage (Firebase/AWS S3)
- Confirm fields & UI with client (cards layout, notes always visible)

## Monday, 11 August
- Auth & roles (Advisor/Admin)
- Create DB schemas/collections: clients, goals, touchpoints, tools_used, automations, nca_logs, ebu_logs
- Set up file storage for attachments (PDF/images)

## Tuesday, 12 August
- Client CRUD: add/edit/list in CRM
- Form validations (Aadhaar/PAN masks)
- Notes (always-visible) + file attachments

## Wednesday, 13 August
- Client Profile screen with segmented cards
- Timeline component scaffold (vertical) linked to client
- Auto-log on create/update hooks

## Thursday, 14 August
- Goals module: Retirement/Education/Vacation/Car/House
- Fields: goal amount, tenure, fund mapping, progress
- Add-to-timeline on save

## Friday, 15 August
- Touchpoints: meeting date, type dropdown (Portfolio Review, etc.), description, next meeting date
- List + edit history
- Prep reminder hooks

## Saturday, 16 August
- Tools (Cash Surplus, Risk Appetite, HLV) – input & results
- Persist 'tools used' to client profile
- Optional: attach outputs

## Sunday, 17 August
- Automations foundation: choose provider (SendGrid/Mailgun for email; Twilio/Exotel for calls/SMS)
- Set up templates (birthday, premium, SIP)
- Infrastructure: queues, retries, logs

## Monday, 18 August
- Birthday automation: daily checker (upcoming 7 days) @09:00 IST
- Message library + optional image/video upload
- Test with 5 dummy clients

## Tuesday, 19 August
- Premium reminders: 15/10/5 days before due date
- Edge cases (weekends, missing dates) + idempotency
- Agent call tasks (create task + notify)

## Wednesday, 20 August
- SIP reminders: monthly cadence; allow pause/skip
- Central Notification Log (status, attempts, errors)
- Admin toggles per client (opt-in/out)

## Thursday, 21 August
- Newsletter: Python scraping (SEBI, Moneycontrol, ET, Mint)
- Summarization pipeline + HTML template
- Admin preview & 'Send now' button

## Friday, 22 August
- NCA popup on 'Add Client' + logs
- EBU prompt on dashboard + logs
- Access audits & activity trail

## Saturday, 23 August
- PDF export: selectable sections (Profile, Tools, Goals, Notes)
- Branding header/footer, page numbers
- Print-friendly views in app

## Sunday, 24 August
- Full QA: 30 test clients + newsletter dry run (rate limits)
- Security pass: auth rules, PII encryption at rest, backups
- Monitoring/alerts dashboards

## Monday, 25 August
- Launch: deploy mobile/web, set ENV keys, enable cron jobs
- Hypercare window + rollback plan
- Client demo & sign-off

