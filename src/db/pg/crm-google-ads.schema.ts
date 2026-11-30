import {
  index,
  integer,
  pgTable,
  real,
  text,
  uniqueIndex,
} from "drizzle-orm/pg-core";
import { account, user } from "./better-auth-schema";
import { createdAt, updatedAt, orgId, micros } from "./crm-columns";
import { GOOGLE_ADS_ACCOUNT_STATUSES } from "../../shared/lead-crm";

// Postgres twins of src/db/crm-*.schema.ts (kept in parity by
// src/db/schema-parity.test.ts). Lead Intelligence CRM
// (specs/0011-lead-intelligence-crm.md).
//
// organizations / users / organization_members are the better-auth
// `organization` / `user` / `member` tables; every table here carries
// `organization_id` and repositories MUST filter on it (no Postgres RLS on D1,
// see the spec's "Tenant isolation" section).
//
// Money is stored as integer micros (Google Ads convention) next to an ISO-4217
// currency code; never sum micros across different currency codes.
// Timestamps are ISO-8601 UTC text like the rest of the schema.

// OAuth tokens live in better-auth `account` (providerId "google-ads"), like
// GSC/GA4. This row records whose grant the org uses to call the Ads API.
export const googleOauthConnections = pgTable(
  "google_oauth_connections",
  {
    id: text("id").primaryKey(),
    organizationId: orgId(),
    authAccountId: text("auth_account_id")
      .notNull()
      .references(() => account.id, { onDelete: "cascade" }),
    connectedByUserId: text("connected_by_user_id")
      .notNull()
      .references(() => user.id, { onDelete: "cascade" }),
    googleAccountEmail: text("google_account_email"),
    revokedAt: text("revoked_at"),
    createdAt: createdAt(),
    updatedAt: updatedAt(),
  },
  (table) => [
    uniqueIndex("google_oauth_connections_org_account_idx").on(
      table.organizationId,
      table.authAccountId,
    ),
  ],
);
export const googleAdsManagerAccounts = pgTable(
  "google_ads_manager_accounts",
  {
    id: text("id").primaryKey(),
    organizationId: orgId(),
    oauthConnectionId: text("oauth_connection_id")
      .notNull()
      .references(() => googleOauthConnections.id, { onDelete: "cascade" }),
    // 10-digit customer id without dashes; sent as login-customer-id.
    customerId: text("customer_id").notNull(),
    descriptiveName: text("descriptive_name"),
    currencyCode: text("currency_code"),
    timeZone: text("time_zone"),
    status: text("status", { enum: GOOGLE_ADS_ACCOUNT_STATUSES })
      .notNull()
      .default("unknown"),
    lastSyncedAt: text("last_synced_at"),
    createdAt: createdAt(),
    updatedAt: updatedAt(),
  },
  (table) => [
    uniqueIndex("google_ads_manager_accounts_org_customer_idx").on(
      table.organizationId,
      table.customerId,
    ),
  ],
);
export const googleAdsClientAccounts = pgTable(
  "google_ads_client_accounts",
  {
    id: text("id").primaryKey(),
    organizationId: orgId(),
    // Null for a directly linked (non-MCC) account.
    managerAccountId: text("manager_account_id").references(
      () => googleAdsManagerAccounts.id,
      { onDelete: "set null" },
    ),
    customerId: text("customer_id").notNull(),
    descriptiveName: text("descriptive_name"),
    currencyCode: text("currency_code").notNull(),
    timeZone: text("time_zone").notNull(),
    status: text("status", { enum: GOOGLE_ADS_ACCOUNT_STATUSES })
      .notNull()
      .default("unknown"),
    lastSyncedAt: text("last_synced_at"),
    createdAt: createdAt(),
    updatedAt: updatedAt(),
  },
  (table) => [
    uniqueIndex("google_ads_client_accounts_org_customer_idx").on(
      table.organizationId,
      table.customerId,
    ),
    index("google_ads_client_accounts_manager_idx").on(table.managerAccountId),
  ],
);
export const campaigns = pgTable(
  "campaigns",
  {
    id: text("id").primaryKey(),
    organizationId: orgId(),
    clientAccountId: text("client_account_id")
      .notNull()
      .references(() => googleAdsClientAccounts.id, { onDelete: "cascade" }),
    googleCampaignId: text("google_campaign_id").notNull(),
    name: text("name").notNull(),
    status: text("status").notNull(),
    channelType: text("channel_type"),
    createdAt: createdAt(),
    updatedAt: updatedAt(),
  },
  (table) => [
    uniqueIndex("campaigns_account_google_idx").on(
      table.clientAccountId,
      table.googleCampaignId,
    ),
    index("campaigns_org_idx").on(table.organizationId),
  ],
);
export const adGroups = pgTable(
  "ad_groups",
  {
    id: text("id").primaryKey(),
    organizationId: orgId(),
    campaignId: text("campaign_id")
      .notNull()
      .references(() => campaigns.id, { onDelete: "cascade" }),
    googleAdGroupId: text("google_ad_group_id").notNull(),
    name: text("name").notNull(),
    status: text("status").notNull(),
    createdAt: createdAt(),
    updatedAt: updatedAt(),
  },
  (table) => [
    uniqueIndex("ad_groups_campaign_google_idx").on(
      table.campaignId,
      table.googleAdGroupId,
    ),
    index("ad_groups_org_idx").on(table.organizationId),
  ],
);
export const ads = pgTable(
  "ads",
  {
    id: text("id").primaryKey(),
    organizationId: orgId(),
    adGroupId: text("ad_group_id")
      .notNull()
      .references(() => adGroups.id, { onDelete: "cascade" }),
    googleAdId: text("google_ad_id").notNull(),
    adType: text("ad_type"),
    status: text("status").notNull(),
    createdAt: createdAt(),
    updatedAt: updatedAt(),
  },
  (table) => [
    uniqueIndex("ads_ad_group_google_idx").on(
      table.adGroupId,
      table.googleAdId,
    ),
    index("ads_org_idx").on(table.organizationId),
  ],
);

// Spend/volume per campaign per day per device, synced from the Ads API in the
// client account's currency and time zone. `conversion_value_micros` is
// Google-reported and is never mixed with CRM revenue.
export const campaignDailyMetrics = pgTable(
  "campaign_daily_metrics",
  {
    id: text("id").primaryKey(),
    organizationId: orgId(),
    campaignId: text("campaign_id")
      .notNull()
      .references(() => campaigns.id, { onDelete: "cascade" }),
    date: text("date").notNull(), // YYYY-MM-DD, account time zone
    device: text("device").notNull(),
    costMicros: micros("cost_micros").notNull().default(0),
    impressions: integer("impressions").notNull().default(0),
    clicks: integer("clicks").notNull().default(0),
    googleConversions: real("google_conversions").notNull().default(0),
    googleConversionValueMicros: micros("google_conversion_value_micros")
      .notNull()
      .default(0),
    syncedAt: text("synced_at").notNull(),
  },
  (table) => [
    uniqueIndex("campaign_daily_metrics_campaign_date_device_idx").on(
      table.campaignId,
      table.date,
      table.device,
    ),
    index("campaign_daily_metrics_org_date_idx").on(
      table.organizationId,
      table.date,
    ),
  ],
);
export const conversionActions = pgTable(
  "conversion_actions",
  {
    id: text("id").primaryKey(),
    organizationId: orgId(),
    clientAccountId: text("client_account_id")
      .notNull()
      .references(() => googleAdsClientAccounts.id, { onDelete: "cascade" }),
    googleConversionActionId: text("google_conversion_action_id").notNull(),
    name: text("name").notNull(),
    type: text("type").notNull(), // e.g. UPLOAD_CLICKS
    status: text("status").notNull(),
    syncedAt: text("synced_at").notNull(),
  },
  (table) => [
    uniqueIndex("conversion_actions_account_google_idx").on(
      table.clientAccountId,
      table.googleConversionActionId,
    ),
  ],
);
