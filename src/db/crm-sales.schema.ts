import {
  index,
  integer,
  primaryKey,
  sqliteTable,
  text,
  uniqueIndex,
} from "drizzle-orm/sqlite-core";
import { sql } from "drizzle-orm";
import { organization, user } from "./better-auth-schema";
import { googleAdsClientAccounts } from "./crm-google-ads.schema";
import { leads } from "./crm-leads.schema";
import { createdAt, updatedAt, orgId, micros, bool } from "./crm-columns";
import {
  ASSIGNMENT_METHODS,
  AUTO_ASSIGNMENT_MODES,
  CRM_ROLES,
  FOLLOWUP_OUTCOMES,
  FOLLOWUP_TYPES,
  OPPORTUNITY_STAGES,
  REVENUE_SOURCES,
  UPLOAD_SCHEDULES,
} from "../shared/lead-crm";

// Lead Intelligence CRM (specs/0011-lead-intelligence-crm.md). Tenant
// isolation rules are in crm-google-ads.schema.ts.

// CRM role per org member, separate from better-auth's owner/admin/member
// (which governs billing and membership, not CRM data).
export const crmMemberRoles = sqliteTable(
  "crm_member_roles",
  {
    organizationId: orgId(),
    userId: text("user_id")
      .notNull()
      .references(() => user.id, { onDelete: "cascade" }),
    role: text("role", { enum: CRM_ROLES }).notNull(),
    createdAt: createdAt(),
    updatedAt: updatedAt(),
  },
  (table) => [primaryKey({ columns: [table.organizationId, table.userId] })],
);
export const crmSettings = sqliteTable("crm_settings", {
  organizationId: text("organization_id")
    .primaryKey()
    .references(() => organization.id, { onDelete: "cascade" }),
  autoUploadEnabled: bool("auto_upload_enabled").notNull().default(false),
  uploadSchedule: text("upload_schedule", { enum: UPLOAD_SCHEDULES })
    .notNull()
    .default("hourly"),
  autoAssignmentMode: text("auto_assignment_mode", {
    enum: AUTO_ASSIGNMENT_MODES,
  })
    .notNull()
    .default("off"),
  firstContactSlaMinutes: integer("first_contact_sla_minutes")
    .notNull()
    .default(60),
  // Currency used for cross-account agency totals (with exchange_rates).
  reportingCurrency: text("reporting_currency").notNull().default("USD"),
  updatedAt: updatedAt(),
});
export const salesTeams = sqliteTable(
  "sales_teams",
  {
    id: text("id").primaryKey(),
    organizationId: orgId(),
    name: text("name").notNull(),
    createdAt: createdAt(),
  },
  (table) => [
    uniqueIndex("sales_teams_org_name_idx").on(
      table.organizationId,
      table.name,
    ),
  ],
);
export const salesRepresentatives = sqliteTable(
  "sales_representatives",
  {
    id: text("id").primaryKey(),
    organizationId: orgId(),
    userId: text("user_id").references(() => user.id, {
      onDelete: "set null",
    }),
    teamId: text("team_id").references(() => salesTeams.id, {
      onDelete: "set null",
    }),
    displayName: text("display_name").notNull(),
    email: text("email"),
    isActive: bool("is_active").notNull().default(true),
    // Round-robin cursor: next auto-assignment goes to the active eligible rep
    // with the oldest value (nulls first).
    lastAutoAssignedAt: text("last_auto_assigned_at"),
    createdAt: createdAt(),
    updatedAt: updatedAt(),
  },
  (table) => [
    uniqueIndex("sales_representatives_org_user_idx").on(
      table.organizationId,
      table.userId,
    ),
    index("sales_representatives_team_idx").on(table.teamId),
  ],
);

// Account-specific reps: when present, auto-assignment for a client account's
// leads is restricted to these reps.
export const salesRepClientAccounts = sqliteTable(
  "sales_rep_client_accounts",
  {
    salesRepId: text("sales_rep_id")
      .notNull()
      .references(() => salesRepresentatives.id, { onDelete: "cascade" }),
    clientAccountId: text("client_account_id")
      .notNull()
      .references(() => googleAdsClientAccounts.id, { onDelete: "cascade" }),
    organizationId: orgId(),
  },
  (table) => [
    primaryKey({ columns: [table.salesRepId, table.clientAccountId] }),
    index("sales_rep_client_accounts_account_idx").on(table.clientAccountId),
  ],
);

// Assignment history; the open row (unassigned_at IS NULL) is the owner.
export const leadAssignments = sqliteTable(
  "lead_assignments",
  {
    id: text("id").primaryKey(),
    organizationId: orgId(),
    leadId: text("lead_id")
      .notNull()
      .references(() => leads.id, { onDelete: "cascade" }),
    salesRepId: text("sales_rep_id")
      .notNull()
      .references(() => salesRepresentatives.id, { onDelete: "cascade" }),
    method: text("method", { enum: ASSIGNMENT_METHODS }).notNull(),
    assignedByUserId: text("assigned_by_user_id").references(() => user.id, {
      onDelete: "set null",
    }),
    assignedAt: text("assigned_at").notNull(),
    unassignedAt: text("unassigned_at"),
  },
  (table) => [
    uniqueIndex("lead_assignments_open_idx")
      .on(table.leadId)
      .where(sql`${table.unassignedAt} IS NULL`),
    index("lead_assignments_rep_idx").on(table.salesRepId, table.assignedAt),
  ],
);

// Calls, emails, callbacks, appointments and tasks. A row with `due_at` and no
// `completed_at` is pending; past `due_at` it is overdue.
export const leadFollowups = sqliteTable(
  "lead_followups",
  {
    id: text("id").primaryKey(),
    organizationId: orgId(),
    leadId: text("lead_id")
      .notNull()
      .references(() => leads.id, { onDelete: "cascade" }),
    salesRepId: text("sales_rep_id").references(() => salesRepresentatives.id, {
      onDelete: "set null",
    }),
    type: text("type", { enum: FOLLOWUP_TYPES }).notNull(),
    dueAt: text("due_at"),
    completedAt: text("completed_at"),
    outcome: text("outcome", { enum: FOLLOWUP_OUTCOMES }),
    notes: text("notes"),
    createdByUserId: text("created_by_user_id").references(() => user.id, {
      onDelete: "set null",
    }),
    createdAt: createdAt(),
  },
  (table) => [
    index("lead_followups_lead_idx").on(table.leadId, table.createdAt),
    index("lead_followups_org_due_idx").on(
      table.organizationId,
      table.completedAt,
      table.dueAt,
    ),
    index("lead_followups_rep_idx").on(table.salesRepId, table.dueAt),
  ],
);
export const salesOpportunities = sqliteTable(
  "sales_opportunities",
  {
    id: text("id").primaryKey(),
    organizationId: orgId(),
    leadId: text("lead_id")
      .notNull()
      .references(() => leads.id, { onDelete: "cascade" }),
    salesRepId: text("sales_rep_id").references(() => salesRepresentatives.id, {
      onDelete: "set null",
    }),
    stage: text("stage", { enum: OPPORTUNITY_STAGES })
      .notNull()
      .default("open"),
    dealValueMicros: micros("deal_value_micros"),
    currencyCode: text("currency_code").notNull(),
    openedAt: text("opened_at").notNull(),
    closedAt: text("closed_at"),
    updatedAt: updatedAt(),
  },
  (table) => [
    index("sales_opportunities_lead_idx").on(table.leadId),
    index("sales_opportunities_org_stage_idx").on(
      table.organizationId,
      table.stage,
    ),
  ],
);

// Actual booked revenue. Multiple rows per lead are allowed (instalments).
export const salesRevenue = sqliteTable(
  "sales_revenue",
  {
    id: text("id").primaryKey(),
    organizationId: orgId(),
    leadId: text("lead_id")
      .notNull()
      .references(() => leads.id, { onDelete: "cascade" }),
    opportunityId: text("opportunity_id").references(
      () => salesOpportunities.id,
      { onDelete: "set null" },
    ),
    salesRepId: text("sales_rep_id").references(() => salesRepresentatives.id, {
      onDelete: "set null",
    }),
    amountMicros: micros("amount_micros").notNull(),
    currencyCode: text("currency_code").notNull(),
    recognizedAt: text("recognized_at").notNull(),
    source: text("source", { enum: REVENUE_SOURCES }).notNull(),
    // Idempotency key for imports/API; null for manual entries.
    externalRef: text("external_ref"),
    createdByUserId: text("created_by_user_id").references(() => user.id, {
      onDelete: "set null",
    }),
    createdAt: createdAt(),
  },
  (table) => [
    uniqueIndex("sales_revenue_org_external_idx").on(
      table.organizationId,
      table.externalRef,
    ),
    index("sales_revenue_lead_idx").on(table.leadId),
    index("sales_revenue_org_recognized_idx").on(
      table.organizationId,
      table.recognizedAt,
    ),
  ],
);
