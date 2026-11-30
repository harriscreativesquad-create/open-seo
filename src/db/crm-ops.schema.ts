import {
  index,
  integer,
  primaryKey,
  real,
  sqliteTable,
  text,
  uniqueIndex,
} from "drizzle-orm/sqlite-core";
import { sql } from "drizzle-orm";
import { user } from "./better-auth-schema";
import {
  campaigns,
  conversionActions,
  googleAdsClientAccounts,
} from "./crm-google-ads.schema";
import { leadStatusHistory, leads } from "./crm-leads.schema";
import { createdAt, updatedAt, orgId, micros, bool } from "./crm-columns";
import {
  ALERT_SEVERITIES,
  ALERT_TYPES,
  AUDIT_ENTITY_TYPES,
  CONSENT_STATUSES,
  CONVERSION_TRIGGERS,
  CONVERSION_VALUE_STRATEGIES,
  HEALTH_STATUSES,
  NOTIFICATION_EVENTS,
  OFFLINE_CONVERSION_STATUSES,
  TRACKING_HEALTH_CHECKS,
  UPLOAD_ATTEMPT_OUTCOMES,
} from "../shared/lead-crm";

// Lead Intelligence CRM (specs/0011-lead-intelligence-crm.md). Tenant
// isolation rules are in crm-google-ads.schema.ts.
export const conversionMappings = sqliteTable(
  "conversion_mappings",
  {
    id: text("id").primaryKey(),
    organizationId: orgId(),
    clientAccountId: text("client_account_id")
      .notNull()
      .references(() => googleAdsClientAccounts.id, { onDelete: "cascade" }),
    trigger: text("trigger", { enum: CONVERSION_TRIGGERS }).notNull(),
    conversionActionId: text("conversion_action_id")
      .notNull()
      .references(() => conversionActions.id, { onDelete: "cascade" }),
    enabled: bool("enabled").notNull().default(true),
    valueStrategy: text("value_strategy", {
      enum: CONVERSION_VALUE_STRATEGIES,
    })
      .notNull()
      .default("none"),
    fixedValueMicros: micros("fixed_value_micros"),
    currencyCode: text("currency_code").notNull(),
    updatedAt: updatedAt(),
  },
  (table) => [
    uniqueIndex("conversion_mappings_account_trigger_idx").on(
      table.clientAccountId,
      table.trigger,
    ),
  ],
);

// One row per conversion event. `order_id` is a stable event id derived from
// (lead id, trigger), sent to Google as order_id; the unique index makes a
// second enqueue of the same event a no-op.
export const offlineConversionQueue = sqliteTable(
  "offline_conversion_queue",
  {
    id: text("id").primaryKey(),
    organizationId: orgId(),
    leadId: text("lead_id")
      .notNull()
      .references(() => leads.id, { onDelete: "cascade" }),
    clientAccountId: text("client_account_id")
      .notNull()
      .references(() => googleAdsClientAccounts.id, { onDelete: "cascade" }),
    conversionActionId: text("conversion_action_id")
      .notNull()
      .references(() => conversionActions.id, { onDelete: "cascade" }),
    statusHistoryId: text("status_history_id").references(
      () => leadStatusHistory.id,
      { onDelete: "set null" },
    ),
    trigger: text("trigger", { enum: CONVERSION_TRIGGERS }).notNull(),
    orderId: text("order_id").notNull(),
    gclid: text("gclid"),
    gbraid: text("gbraid"),
    wbraid: text("wbraid"),
    // SHA-256 of normalized email/phone for enhanced conversions for leads.
    hashedEmail: text("hashed_email"),
    hashedPhone: text("hashed_phone"),
    adUserDataConsent: text("ad_user_data_consent", {
      enum: CONSENT_STATUSES,
    }).notNull(),
    conversionAt: text("conversion_at").notNull(),
    valueMicros: micros("value_micros"),
    currencyCode: text("currency_code").notNull(),
    status: text("status", { enum: OFFLINE_CONVERSION_STATUSES })
      .notNull()
      .default("pending"),
    attemptCount: integer("attempt_count").notNull().default(0),
    nextAttemptAt: text("next_attempt_at"),
    // Worker lease: a row in "uploading" past this time is reclaimable.
    leaseExpiresAt: text("lease_expires_at"),
    lastErrorCode: text("last_error_code"),
    lastErrorMessage: text("last_error_message"),
    uploadedAt: text("uploaded_at"),
    createdAt: createdAt(),
    updatedAt: updatedAt(),
  },
  (table) => [
    uniqueIndex("offline_conversion_queue_action_order_idx").on(
      table.conversionActionId,
      table.orderId,
    ),
    index("offline_conversion_queue_due_idx").on(
      table.status,
      table.nextAttemptAt,
    ),
    index("offline_conversion_queue_org_status_idx").on(
      table.organizationId,
      table.status,
    ),
    index("offline_conversion_queue_lead_idx").on(table.leadId),
  ],
);
export const offlineConversionUploadLogs = sqliteTable(
  "offline_conversion_upload_logs",
  {
    id: text("id").primaryKey(),
    organizationId: orgId(),
    queueId: text("queue_id")
      .notNull()
      .references(() => offlineConversionQueue.id, { onDelete: "cascade" }),
    attemptNumber: integer("attempt_number").notNull(),
    outcome: text("outcome", { enum: UPLOAD_ATTEMPT_OUTCOMES }).notNull(),
    googleJobId: text("google_job_id"),
    httpStatus: integer("http_status"),
    errorCode: text("error_code"),
    errorMessage: text("error_message"),
    triggeredByUserId: text("triggered_by_user_id").references(() => user.id, {
      onDelete: "set null",
    }),
    createdAt: createdAt(),
  },
  (table) => [
    uniqueIndex("offline_conversion_upload_logs_attempt_idx").on(
      table.queueId,
      table.attemptNumber,
    ),
    index("offline_conversion_upload_logs_org_created_idx").on(
      table.organizationId,
      table.createdAt,
    ),
  ],
);

// Rates as of a date, used only for explicitly converted agency totals. The
// rate and its date are shown wherever a converted figure is displayed.
export const exchangeRates = sqliteTable(
  "exchange_rates",
  {
    id: text("id").primaryKey(),
    baseCurrency: text("base_currency").notNull(),
    quoteCurrency: text("quote_currency").notNull(),
    rateDate: text("rate_date").notNull(),
    rate: real("rate").notNull(),
    source: text("source").notNull(),
    fetchedAt: text("fetched_at").notNull(),
  },
  (table) => [
    uniqueIndex("exchange_rates_pair_date_idx").on(
      table.baseCurrency,
      table.quoteCurrency,
      table.rateDate,
    ),
  ],
);

// Append-only check results per account.
export const trackingHealth = sqliteTable(
  "tracking_health",
  {
    id: text("id").primaryKey(),
    organizationId: orgId(),
    clientAccountId: text("client_account_id")
      .notNull()
      .references(() => googleAdsClientAccounts.id, { onDelete: "cascade" }),
    checkType: text("check_type", { enum: TRACKING_HEALTH_CHECKS }).notNull(),
    status: text("status", { enum: HEALTH_STATUSES }).notNull(),
    metricValue: real("metric_value"),
    detail: text("detail"),
    checkedAt: text("checked_at").notNull(),
  },
  (table) => [
    index("tracking_health_account_check_idx").on(
      table.clientAccountId,
      table.checkType,
      table.checkedAt,
    ),
  ],
);
export const agencyAlerts = sqliteTable(
  "agency_alerts",
  {
    id: text("id").primaryKey(),
    organizationId: orgId(),
    type: text("type", { enum: ALERT_TYPES }).notNull(),
    severity: text("severity", { enum: ALERT_SEVERITIES }).notNull(),
    title: text("title").notNull(),
    detail: text("detail"),
    // Same condition re-detected while open updates the existing alert.
    dedupeKey: text("dedupe_key").notNull(),
    clientAccountId: text("client_account_id").references(
      () => googleAdsClientAccounts.id,
      { onDelete: "cascade" },
    ),
    campaignId: text("campaign_id").references(() => campaigns.id, {
      onDelete: "cascade",
    }),
    leadId: text("lead_id").references(() => leads.id, {
      onDelete: "cascade",
    }),
    offlineConversionId: text("offline_conversion_id").references(
      () => offlineConversionQueue.id,
      { onDelete: "cascade" },
    ),
    resolvedAt: text("resolved_at"),
    acknowledgedByUserId: text("acknowledged_by_user_id").references(
      () => user.id,
      { onDelete: "set null" },
    ),
    createdAt: createdAt(),
    updatedAt: updatedAt(),
  },
  (table) => [
    uniqueIndex("agency_alerts_open_dedupe_idx")
      .on(table.organizationId, table.dedupeKey)
      .where(sql`${table.resolvedAt} IS NULL`),
    index("agency_alerts_org_created_idx").on(
      table.organizationId,
      table.createdAt,
    ),
  ],
);
export const notificationPreferences = sqliteTable(
  "notification_preferences",
  {
    organizationId: orgId(),
    userId: text("user_id")
      .notNull()
      .references(() => user.id, { onDelete: "cascade" }),
    event: text("event", { enum: NOTIFICATION_EVENTS }).notNull(),
    inApp: bool("in_app").notNull().default(true),
    email: bool("email").notNull().default(false),
    updatedAt: updatedAt(),
  },
  (table) => [
    primaryKey({
      columns: [table.organizationId, table.userId, table.event],
    }),
  ],
);

// In-app notification inbox. Email delivery is recorded via `emailed_at`.
export const notifications = sqliteTable(
  "notifications",
  {
    id: text("id").primaryKey(),
    organizationId: orgId(),
    userId: text("user_id")
      .notNull()
      .references(() => user.id, { onDelete: "cascade" }),
    event: text("event", { enum: NOTIFICATION_EVENTS }).notNull(),
    title: text("title").notNull(),
    leadId: text("lead_id").references(() => leads.id, {
      onDelete: "cascade",
    }),
    alertId: text("alert_id").references(() => agencyAlerts.id, {
      onDelete: "cascade",
    }),
    readAt: text("read_at"),
    emailedAt: text("emailed_at"),
    createdAt: createdAt(),
  },
  (table) => [
    index("notifications_user_idx").on(
      table.userId,
      table.readAt,
      table.createdAt,
    ),
  ],
);

// Who changed what. `changes` is a JSON snapshot of the changed fields
// ({field: [before, after]}) for display only; it is never queried relationally.
export const auditLogs = sqliteTable(
  "audit_logs",
  {
    id: text("id").primaryKey(),
    organizationId: orgId(),
    actorUserId: text("actor_user_id").references(() => user.id, {
      onDelete: "set null",
    }),
    action: text("action").notNull(),
    entityType: text("entity_type", { enum: AUDIT_ENTITY_TYPES }).notNull(),
    entityId: text("entity_id").notNull(),
    changes: text("changes"),
    createdAt: createdAt(),
  },
  (table) => [
    index("audit_logs_org_created_idx").on(
      table.organizationId,
      table.createdAt,
    ),
    index("audit_logs_entity_idx").on(table.entityType, table.entityId),
  ],
);
