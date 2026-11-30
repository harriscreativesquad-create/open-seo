# Lead Intelligence CRM: scoring, revenue attribution, offline conversions, agency overview, sales follow-up

## Status

Proposed. This change adds the schema only: tables and migrations for SQLite (D1) and Postgres. The modules ship in the phases listed under [Delivery plan](#delivery-plan).

## Context

The product brief ("17. Advanced Agency Intelligence & Automation Modules") asks for five modules on top of a Leads CRM, a Google Ads MCC integration, an Offline Conversion Engine and an Overview Matrix dashboard:

- **A.** lead scoring
- **B.** revenue attribution and ROI
- **C.** automated offline conversion upload
- **D.** multi-client agency overview
- **E.** sales follow-up automation

None of the four foundations exist in OpenSEO yet. The brief also assumes Supabase with Row Level Security. OpenSEO instead runs Drizzle on Cloudflare D1 (SQLite) for hosted and self-hosted builds and on Postgres for the Postgres deployment. Every schema change must work on both, and `src/db/schema-parity.test.ts` enforces that.

This spec maps the brief onto that stack. It defines the data model once, so the modules are built on one consistent base instead of five separate ones.

## Decision

### Mapping the brief onto OpenSEO

| Brief                             | OpenSEO                                                                                                                                                                                                                                              |
| --------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `organizations`                   | better-auth `organization` (existing)                                                                                                                                                                                                                |
| `users`                           | better-auth `user` (existing)                                                                                                                                                                                                                        |
| `organization_members`            | better-auth `member` (existing), plus `crm_member_roles` for CRM permissions                                                                                                                                                                         |
| `google_oauth_connections`        | New table. Tokens stay in better-auth `account` under a `google-ads` `genericOAuth` provider, as with GSC (spec 0003) and GA4 (spec 0007).                                                                                                           |
| Supabase RLS                      | Tenant isolation in the service and repository layer (see below)                                                                                                                                                                                     |
| Every other table in section 17.G | `src/db/crm-*.schema.ts` (google-ads, leads, sales, ops) and their twins in `src/db/pg/`                                                                                                                                                             |
| Not in the brief, but required    | `campaign_daily_metrics` (spend for CPL and ROAS), `lead_scoring_weights` and `lead_score_factors` (configurable, transparent scoring), `sales_teams`, `sales_rep_client_accounts`, `crm_settings`, `exchange_rates`, `notifications` (in-app inbox) |

### Tenant isolation (replaces RLS)

D1 has no row-level security. The app's Postgres connection also uses a single role, so RLS policies would not see the caller there either. Isolation is therefore enforced in code:

- Every CRM table has a non-null `organization_id` foreign key to `organization`, with `ON DELETE CASCADE`.
- Server functions resolve the caller's active organization from the session, using the same middleware as projects (spec 0001). Clients never send an organization id.
- Every repository function takes `organizationId` as its first argument and filters on it. A child row is fetched through its organization-scoped parent, or with an `organization_id = ?` predicate. A lookup by id alone is never enough.
- A repository test runs against real SQLite and asserts that each read returns nothing when called with another organization's id. This is the RLS-equivalent guard.

### Roles and permissions

`crm_member_roles` assigns each org member one CRM role. better-auth `owner` and `admin` members are treated as CRM `admin` when they have no row.

| Capability                                                                  | admin | ppc_manager  | sales_manager | sales_rep      | viewer |
| --------------------------------------------------------------------------- | ----- | ------------ | ------------- | -------------- | ------ |
| Connect Google Ads, conversion mappings, upload automation, scoring weights | ✓     | ✓ (no OAuth) |               |                |        |
| Manual or bulk upload, retry failed uploads                                 | ✓     | ✓            |               |                |        |
| Assign and reassign leads, manage reps and teams                            | ✓     |              | ✓             |                |        |
| Update status, notes, follow-ups, opportunities and revenue on a lead       | ✓     |              | ✓             | own leads only |        |
| Read dashboards                                                             | ✓     | ✓            | ✓             | own leads only | ✓      |

Every mutation in the CRM writes an `audit_logs` row in the same `runBatch` as the change it records. Each row stores the actor, the action, the entity and a JSON snapshot of the changed fields. The snapshot is for display only and is never queried relationally.

### Data model conventions

- **Money** is stored as integer micros (bigint on Postgres) with an ISO-4217 `currency_code` beside it. This is the same convention Google Ads uses, so values pass to the API without float rounding.
- **History is append-only.** `lead_status_history`, `lead_attribution`, `lead_scores`, `lead_assignments`, `tracking_health` and `offline_conversion_upload_logs` are never updated in place, except to close a row: `unassigned_at`, and `is_current = false` on a superseded score.
- **Partial unique indexes** enforce "exactly one current row":
  - one credited touchpoint per lead
  - one current score per lead
  - one open assignment per lead
  - one open alert per dedupe key
- **Unknown is not false.** `leads.service_match` and `leads.budget_qualified` are nullable tri-states. Missing tracking data never scores a lead down and never marks it invalid.
- **Timestamps** are ISO-8601 UTC text, matching the rest of the schema.

### A. Lead scoring

A score is the sum of points for the factors a lead satisfies, clamped to 0–100. Admins can override any factor's points in `lead_scoring_weights`; a factor with no row uses its default.

| Factor               | Satisfied when                                                | Default points |
| -------------------- | ------------------------------------------------------------- | -------------- |
| `valid_email`        | syntactically valid and not a disposable domain               | 5              |
| `valid_phone`        | parses to a valid E.164 number                                | 5              |
| `successful_contact` | a follow-up with outcome `connected`                          | 10             |
| `customer_response`  | outcome `email_replied` or `connected`, or status `responded` | 10             |
| `service_match`      | `leads.service_match = true`                                  | 10             |
| `budget_qualified`   | `leads.budget_qualified = true`                               | 10             |
| `appointment_booked` | an `appointment` follow-up exists                             | 15             |
| `sales_opportunity`  | a `sales_opportunities` row exists                            | 10             |
| `qualified_status`   | status history has reached `qualified`                        | 10             |
| `closed_won`         | status `won`                                                  | 15             |

The bands are 0–30 Low, 31–60 Medium, 61–80 High and 81–100 Sales Ready.

The score is recomputed when any input changes: lead edits, status changes, follow-ups and opportunities. A recompute writes a new `lead_scores` row plus its `lead_score_factors` rows and closes the previous row, all in one `runBatch`. The lead page shows the factor breakdown. Changing the weights triggers a background rescore of open leads. Each row's own score stays as it was computed.

Dashboard aggregates read from the current score rows, grouped by the credited touchpoint's account, campaign and keyword:

- average score
- count per band
- quality by campaign, keyword and account
- trend: daily average of `computed_at` scores

### B. Revenue attribution and ROI

**Methodology: single-touch, last paid click.** At ingest, every captured click becomes a `lead_attribution` row. The latest click before submission that carries a GCLID, GBRAID or WBRAID is marked `is_credited`. If no row has a click id, the row with the latest UTM campaign match is credited. All revenue, qualified-lead and customer counts attach to campaigns only through the credited touchpoint. A lead's revenue is therefore counted exactly once, however many touchpoints it has. The UI states this methodology next to every attributed figure.

- **CRM revenue** is the sum of `sales_revenue.amount_micros`, dated by `recognized_at`. Revenue can also be bucketed by lead `created_at` (cohort view). The UI labels which view is active.
- **Google-reported conversion value** comes from `campaign_daily_metrics.google_conversion_value_micros`. It is shown in its own column and is never added to CRM revenue.
- **Metrics** (each money figure is computed per currency):
  - CPQL = spend ÷ leads that reached `qualified`
  - cost per customer = spend ÷ leads that reached `won`
  - ROAS = CRM revenue ÷ spend
  - revenue per lead = revenue ÷ leads
  - lead-to-revenue rate = leads with revenue ÷ leads
- **Breakdowns** cover account, campaign, ad group, keyword, search term, device and location. Every breakdown comes from columns on the credited touchpoint.
- **Profitability matrix:** campaign, spend, leads, qualified leads, customers, revenue and ROAS. It supports a comparison period and an account filter.

### C. Automated offline conversion upload

**Trigger.** A lead status change runs one `runBatch` that does three things:

1. updates `leads.status`
2. inserts `lead_status_history`
3. inserts an `offline_conversion_queue` row in `pending` status, if a trigger applies

A trigger applies when the new status is `qualified`, `appointment_scheduled` or `won`, the account has an enabled `conversion_mappings` row for that trigger, and `crm_settings.auto_upload_enabled` is on. Manual upload enqueues the same row on demand.

**Idempotency.**

- `order_id = sha256(lead_id + ":" + trigger)`, so the same lead and trigger always produce the same id.
- The unique index on (`conversion_action_id`, `order_id`) turns a second enqueue into a no-op. The insert uses `ON CONFLICT DO NOTHING`.
- `order_id` is sent to Google as `order_id`, so Google also deduplicates on its side.

**Validation before upload.** A row fails validation, becomes `ineligible` and stores the reason in `last_error_*` when any of these hold:

- No click id, and no hashed email or phone for enhanced conversions for leads.
- `ad_user_data_consent = denied`.
- The click is older than the conversion action's click-through window (default 90 days).
- `conversion_at` is in the future.
- The value is missing under a `fixed`, `deal_value` or `revenue` strategy.
- The currency doesn't match ISO-4217.

Ineligible rows never retry. Other errors are retryable.

**Upload.** A cron tick on the existing `*/5 * * * *` trigger claims due rows and sends them, batched per client account and conversion action, using `ConversionUploadService.UploadClickConversions` with `partial_failure = true`.

- A row is due when its status is `pending`, or `failed` with `next_attempt_at <= now`, and the `crm_settings.upload_schedule` window allows it.
- Claiming sets the status to `uploading` with a lease in `lease_expires_at`. An expired lease is reclaimable after a worker crash.
- Each conversion sends exactly one of GCLID, GBRAID or WBRAID, in that order of preference, because the API rejects more than one.
- Hashed user identifiers are attached for enhanced conversions for leads.
- `login-customer-id` is the MCC's customer id.

**Recording the result.** Every attempt writes `offline_conversion_upload_logs`.

- A row becomes `uploaded`, with `uploaded_at` set, only when the response contains a result for it and no partial-failure error at its index.
- Transport errors, 5xx responses and `RESOURCE_EXHAUSTED` set `failed`, with exponential backoff of 5 minutes × 2ⁿ capped at 24 hours. After 8 attempts the row becomes `dead`.
- Permanent API errors, such as an unparseable click or a conversion action not found, become `dead` immediately with the Google error code and message.
- An unconfirmed upload is never marked successful.

**Controls.** The upload page provides:

- the auto-upload toggle and the per-trigger toggle (`conversion_mappings.enabled`)
- manual upload of one lead, and bulk upload of selected leads
- schedule: immediate, hourly or daily
- retry: `failed`/`dead` → `pending` with a reset backoff (attempt count kept)
- conversion action mapping and value mapping
- the upload log
- an `upload_failed` alert and notification whenever a row turns `dead`

### D. Agency Overview

KPI cards and the client-account table read from `google_ads_*`, `campaign_daily_metrics` and the CRM tables. They are filtered by MCC, client account and date range.

**Currency rule.** Monetary figures are grouped by `currency_code` and shown per currency by default. A single agency total in `crm_settings.reporting_currency` appears only when every currency in scope has an `exchange_rates` row. The rate used is the most recent `rate_date` on or before the period's end. The converted total shows each rate and its date. If a rate is missing, the converted total is hidden with an explanation; the app never guesses.

**Upload success rate** = uploaded ÷ (uploaded + dead) for rows created in the period. `pending`, `uploading` and `ineligible` rows are excluded.

**Account health** is the worst `tracking_health` status from the latest run of each check: click-id capture rate, auto-tagging enabled, conversion action status, lead-ingest recency and upload success rate.

**Alerts.** An hourly job evaluates the following rules and writes `agency_alerts`, keyed by `dedupe_key`:

- no lead in N days
- CPL more than X% above the previous period
- share of Low-band leads above a threshold
- uploads that turned `dead`
- click-id capture below a threshold
- a `tracking_health` error
- new leads uncontacted past the SLA
- average score moving more than X points week over week

An open alert with the same key is updated, not duplicated. Each alert carries the account, campaign, lead or queue foreign key the UI links to. An alert resolves automatically when its rule no longer fires.

### E. Sales follow-up

**Assignment.** An open `lead_assignments` row is the owner. Reassignment closes it and opens a new one in one batch, so ownership history is preserved. Auto-assignment runs at ingest when `crm_settings.auto_assignment_mode` is not `off`. It picks the active rep with the oldest `last_auto_assigned_at`, restricted to that account's reps in `sales_rep_client_accounts` when any exist. A team-based owner is a rep's `team_id`; team managers see the team's leads.

**Follow-ups.** `lead_followups` covers calls, emails, callbacks, appointments and tasks. Each has `due_at`, `completed_at` and `outcome`. Notes go in `lead_notes`.

- A completed call or email that reaches the customer sets `leads.first_contacted_at`, once, and `last_contacted_at`. These two columns power the SLA and "time since last contact" queries without scanning follow-ups.
- Pending = `completed_at IS NULL`. Overdue = pending and `due_at < now`.

**Metrics.**

- first response time = `first_contacted_at − created_at`
- contact rate = leads contacted ÷ leads
- follow-up completion rate = completed ÷ (completed + overdue)
- appointment, qualification and conversion rates use status history
- revenue per rep comes from `sales_revenue.sales_rep_id`
- time to conversion = first `won` history row − `created_at`

**Notifications.** Events fan out to the members whose `notification_preferences` allow them, as an in-app row in `notifications` and optionally an email. Reps are notified about their own leads; managers and admins about all leads. With no preferences row, in-app is on and email is off.

### F. Overview Matrix widgets

The dashboard has five widgets:

1. score distribution
2. campaign revenue and ROAS matrix
3. upload performance
4. multi-account performance
5. follow-up and response time

All five read through one shared filter object: date range, MCC, client account, campaign and conversion action. The filter is parsed with Zod in the server function and applied in each repository query, so every widget answers the same question.

### H. Traceability

The full journey can be joined through foreign keys:

```
MCC → client account → campaign → ad group → ad (lead_attribution) → lead
  → lead_scores → lead_assignments → lead_followups → lead_status_history
  → sales_opportunities / sales_revenue → offline_conversion_queue → upload log
```

Google's raw ids are stored on the touchpoint too, so a lead captured before a campaign sync still links up after it.

## Delivery plan

Each phase is one PR with real reads and writes and no mocked dashboards:

1. **Schema** (this change).
2. **Google Ads connection:** `genericOAuth` provider, MCC and client discovery, hierarchy, conversion action and daily metric sync. This phase needs a Google Ads API developer token.
3. **Lead ingest and CRM core:** a signed ingest endpoint with a per-org key, attribution capture, status changes with history, notes, assignment and the audit log.
4. **Scoring:** weights UI, recompute and score dashboard.
5. **Offline conversions:** mappings, queue, uploader, logs, retries and controls.
6. **Revenue and ROI:** opportunities, revenue entry and import, attribution analytics and the profitability matrix.
7. **Follow-up dashboard,** SLA jobs and notifications, including email through the existing transactional email path.
8. **Agency Overview,** alerts, tracking health and the Overview Matrix widgets.

## Rationale

- Reusing better-auth's organization model keeps one source of truth for membership and billing. A parallel `organizations` table would drift.
- Code-level isolation works the same on D1 and Postgres. RLS would cover only one backend and would bypass the app's single database role anyway.
- Integer micros avoid floating-point drift in revenue and spend sums and match the Google Ads API.
- Single-touch credited attribution prevents double-counting, is easy to explain to a PPC manager, and can be extended later. A different model would read the same `lead_attribution` rows with a different crediting rule.
- A deterministic `order_id` combined with a unique index gives exactly-once enqueueing, and Google-side deduplication covers the upload. This is the brief's "never upload duplicates" requirement.

## Consequences

- Repositories must never query a CRM table by id alone. Review this in every CRM PR. It is a candidate for a `.greptile/` rule once the first repository lands.
- Converted multi-currency totals need an exchange-rate source. Choosing and scheduling that feed is an open decision.
- The Google Ads API requires an approved developer token, and production upload volume requires Standard access.
- Uploading hashed email and phone counts as sending customer data to Google. The `ad_user_data_consent` column and the eligibility check are the control; ingest must capture consent from the site's consent banner.
