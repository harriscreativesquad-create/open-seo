import {
  index,
  integer,
  primaryKey,
  sqliteTable,
  text,
  uniqueIndex,
} from "drizzle-orm/sqlite-core";
import { sql } from "drizzle-orm";
import { user } from "./better-auth-schema";
import {
  adGroups,
  ads,
  campaigns,
  googleAdsClientAccounts,
} from "./crm-google-ads.schema";
import { createdAt, updatedAt, orgId, bool } from "./crm-columns";
import {
  CONSENT_STATUSES,
  LEAD_SCORE_BANDS,
  LEAD_SCORE_FACTORS,
  LEAD_STATUSES,
} from "../shared/lead-crm";

// Lead Intelligence CRM (specs/0011-lead-intelligence-crm.md). Tenant
// isolation rules are in crm-google-ads.schema.ts.
export const leads = sqliteTable(
  "leads",
  {
    id: text("id").primaryKey(),
    organizationId: orgId(),
    // Null when the lead could not be matched to a connected account yet.
    clientAccountId: text("client_account_id").references(
      () => googleAdsClientAccounts.id,
      { onDelete: "set null" },
    ),
    // Idempotency key from the ingest source (form id + submission id).
    sourceRef: text("source_ref").notNull(),
    fullName: text("full_name"),
    email: text("email"),
    phone: text("phone"), // E.164 when parseable
    status: text("status", { enum: LEAD_STATUSES }).notNull().default("new"),
    // Tri-state qualification facts: null = unknown, never treated as false.
    serviceMatch: bool("service_match"),
    budgetQualified: bool("budget_qualified"),
    adUserDataConsent: text("ad_user_data_consent", { enum: CONSENT_STATUSES })
      .notNull()
      .default("unspecified"),
    firstContactedAt: text("first_contacted_at"),
    lastContactedAt: text("last_contacted_at"),
    createdAt: createdAt(),
    updatedAt: updatedAt(),
  },
  (table) => [
    uniqueIndex("leads_org_source_ref_idx").on(
      table.organizationId,
      table.sourceRef,
    ),
    index("leads_org_created_idx").on(table.organizationId, table.createdAt),
    index("leads_org_status_idx").on(table.organizationId, table.status),
    index("leads_client_account_idx").on(table.clientAccountId),
  ],
);

// Append-only touchpoints. Exactly one row per lead is credited
// (last paid click before submission); revenue is attributed only through it,
// so it is never double-counted across touchpoints.
export const leadAttribution = sqliteTable(
  "lead_attribution",
  {
    id: text("id").primaryKey(),
    organizationId: orgId(),
    leadId: text("lead_id")
      .notNull()
      .references(() => leads.id, { onDelete: "cascade" }),
    isCredited: bool("is_credited").notNull().default(false),
    clientAccountId: text("client_account_id").references(
      () => googleAdsClientAccounts.id,
      { onDelete: "set null" },
    ),
    campaignId: text("campaign_id").references(() => campaigns.id, {
      onDelete: "set null",
    }),
    adGroupId: text("ad_group_id").references(() => adGroups.id, {
      onDelete: "set null",
    }),
    adId: text("ad_id").references(() => ads.id, { onDelete: "set null" }),
    // Raw Google ids as captured, kept even before the hierarchy is synced.
    googleCustomerId: text("google_customer_id"),
    googleCampaignId: text("google_campaign_id"),
    googleAdGroupId: text("google_ad_group_id"),
    googleAdId: text("google_ad_id"),
    keyword: text("keyword"),
    matchType: text("match_type"),
    searchTerm: text("search_term"),
    gclid: text("gclid"),
    gbraid: text("gbraid"),
    wbraid: text("wbraid"),
    device: text("device"),
    location: text("location"),
    landingPageUrl: text("landing_page_url"),
    utmSource: text("utm_source"),
    utmMedium: text("utm_medium"),
    utmCampaign: text("utm_campaign"),
    clickedAt: text("clicked_at"),
    createdAt: createdAt(),
  },
  (table) => [
    uniqueIndex("lead_attribution_credited_idx")
      .on(table.leadId)
      .where(sql`${table.isCredited} = 1`),
    index("lead_attribution_lead_idx").on(table.leadId),
    index("lead_attribution_campaign_idx").on(table.campaignId),
    index("lead_attribution_gclid_idx").on(table.gclid),
  ],
);
export const leadStatusHistory = sqliteTable(
  "lead_status_history",
  {
    id: text("id").primaryKey(),
    organizationId: orgId(),
    leadId: text("lead_id")
      .notNull()
      .references(() => leads.id, { onDelete: "cascade" }),
    fromStatus: text("from_status", { enum: LEAD_STATUSES }),
    toStatus: text("to_status", { enum: LEAD_STATUSES }).notNull(),
    changedByUserId: text("changed_by_user_id").references(() => user.id, {
      onDelete: "set null",
    }),
    changedAt: text("changed_at").notNull(),
  },
  (table) => [
    index("lead_status_history_lead_idx").on(table.leadId, table.changedAt),
    index("lead_status_history_org_to_idx").on(
      table.organizationId,
      table.toStatus,
      table.changedAt,
    ),
  ],
);

// Admin-configured points per factor. Missing row = factor's default weight.
export const leadScoringWeights = sqliteTable(
  "lead_scoring_weights",
  {
    organizationId: orgId(),
    factor: text("factor", { enum: LEAD_SCORE_FACTORS }).notNull(),
    points: integer("points").notNull(),
    updatedByUserId: text("updated_by_user_id").references(() => user.id, {
      onDelete: "set null",
    }),
    updatedAt: updatedAt(),
  },
  (table) => [primaryKey({ columns: [table.organizationId, table.factor] })],
);

// Every score computation is kept; `is_current` marks the latest per lead.
export const leadScores = sqliteTable(
  "lead_scores",
  {
    id: text("id").primaryKey(),
    organizationId: orgId(),
    leadId: text("lead_id")
      .notNull()
      .references(() => leads.id, { onDelete: "cascade" }),
    score: integer("score").notNull(), // clamped 0–100
    band: text("band", { enum: LEAD_SCORE_BANDS }).notNull(),
    isCurrent: bool("is_current").notNull().default(true),
    computedAt: text("computed_at").notNull(),
  },
  (table) => [
    uniqueIndex("lead_scores_current_idx")
      .on(table.leadId)
      .where(sql`${table.isCurrent} = 1`),
    index("lead_scores_lead_idx").on(table.leadId, table.computedAt),
    index("lead_scores_org_band_idx").on(
      table.organizationId,
      table.isCurrent,
      table.band,
    ),
  ],
);

// Transparency: which factors contributed and with how many points.
export const leadScoreFactors = sqliteTable(
  "lead_score_factors",
  {
    leadScoreId: text("lead_score_id")
      .notNull()
      .references(() => leadScores.id, { onDelete: "cascade" }),
    factor: text("factor", { enum: LEAD_SCORE_FACTORS }).notNull(),
    points: integer("points").notNull(),
  },
  (table) => [primaryKey({ columns: [table.leadScoreId, table.factor] })],
);
export const leadNotes = sqliteTable(
  "lead_notes",
  {
    id: text("id").primaryKey(),
    organizationId: orgId(),
    leadId: text("lead_id")
      .notNull()
      .references(() => leads.id, { onDelete: "cascade" }),
    authorUserId: text("author_user_id").references(() => user.id, {
      onDelete: "set null",
    }),
    body: text("body").notNull(),
    createdAt: createdAt(),
  },
  (table) => [index("lead_notes_lead_idx").on(table.leadId, table.createdAt)],
);
