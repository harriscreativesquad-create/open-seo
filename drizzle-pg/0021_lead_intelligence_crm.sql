CREATE TABLE "ad_groups" (
	"id" text PRIMARY KEY NOT NULL,
	"organization_id" text NOT NULL,
	"campaign_id" text NOT NULL,
	"google_ad_group_id" text NOT NULL,
	"name" text NOT NULL,
	"status" text NOT NULL,
	"created_at" text DEFAULT to_char(now() AT TIME ZONE 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') NOT NULL,
	"updated_at" text DEFAULT to_char(now() AT TIME ZONE 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') NOT NULL
);
--> statement-breakpoint
CREATE TABLE "ads" (
	"id" text PRIMARY KEY NOT NULL,
	"organization_id" text NOT NULL,
	"ad_group_id" text NOT NULL,
	"google_ad_id" text NOT NULL,
	"ad_type" text,
	"status" text NOT NULL,
	"created_at" text DEFAULT to_char(now() AT TIME ZONE 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') NOT NULL,
	"updated_at" text DEFAULT to_char(now() AT TIME ZONE 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') NOT NULL
);
--> statement-breakpoint
CREATE TABLE "agency_alerts" (
	"id" text PRIMARY KEY NOT NULL,
	"organization_id" text NOT NULL,
	"type" text NOT NULL,
	"severity" text NOT NULL,
	"title" text NOT NULL,
	"detail" text,
	"dedupe_key" text NOT NULL,
	"client_account_id" text,
	"campaign_id" text,
	"lead_id" text,
	"offline_conversion_id" text,
	"resolved_at" text,
	"acknowledged_by_user_id" text,
	"created_at" text DEFAULT to_char(now() AT TIME ZONE 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') NOT NULL,
	"updated_at" text DEFAULT to_char(now() AT TIME ZONE 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') NOT NULL
);
--> statement-breakpoint
CREATE TABLE "audit_logs" (
	"id" text PRIMARY KEY NOT NULL,
	"organization_id" text NOT NULL,
	"actor_user_id" text,
	"action" text NOT NULL,
	"entity_type" text NOT NULL,
	"entity_id" text NOT NULL,
	"changes" text,
	"created_at" text DEFAULT to_char(now() AT TIME ZONE 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') NOT NULL
);
--> statement-breakpoint
CREATE TABLE "campaign_daily_metrics" (
	"id" text PRIMARY KEY NOT NULL,
	"organization_id" text NOT NULL,
	"campaign_id" text NOT NULL,
	"date" text NOT NULL,
	"device" text NOT NULL,
	"cost_micros" bigint DEFAULT 0 NOT NULL,
	"impressions" integer DEFAULT 0 NOT NULL,
	"clicks" integer DEFAULT 0 NOT NULL,
	"google_conversions" real DEFAULT 0 NOT NULL,
	"google_conversion_value_micros" bigint DEFAULT 0 NOT NULL,
	"synced_at" text NOT NULL
);
--> statement-breakpoint
CREATE TABLE "campaigns" (
	"id" text PRIMARY KEY NOT NULL,
	"organization_id" text NOT NULL,
	"client_account_id" text NOT NULL,
	"google_campaign_id" text NOT NULL,
	"name" text NOT NULL,
	"status" text NOT NULL,
	"channel_type" text,
	"created_at" text DEFAULT to_char(now() AT TIME ZONE 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') NOT NULL,
	"updated_at" text DEFAULT to_char(now() AT TIME ZONE 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') NOT NULL
);
--> statement-breakpoint
CREATE TABLE "conversion_actions" (
	"id" text PRIMARY KEY NOT NULL,
	"organization_id" text NOT NULL,
	"client_account_id" text NOT NULL,
	"google_conversion_action_id" text NOT NULL,
	"name" text NOT NULL,
	"type" text NOT NULL,
	"status" text NOT NULL,
	"synced_at" text NOT NULL
);
--> statement-breakpoint
CREATE TABLE "conversion_mappings" (
	"id" text PRIMARY KEY NOT NULL,
	"organization_id" text NOT NULL,
	"client_account_id" text NOT NULL,
	"trigger" text NOT NULL,
	"conversion_action_id" text NOT NULL,
	"enabled" boolean DEFAULT true NOT NULL,
	"value_strategy" text DEFAULT 'none' NOT NULL,
	"fixed_value_micros" bigint,
	"currency_code" text NOT NULL,
	"updated_at" text DEFAULT to_char(now() AT TIME ZONE 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') NOT NULL
);
--> statement-breakpoint
CREATE TABLE "crm_member_roles" (
	"organization_id" text NOT NULL,
	"user_id" text NOT NULL,
	"role" text NOT NULL,
	"created_at" text DEFAULT to_char(now() AT TIME ZONE 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') NOT NULL,
	"updated_at" text DEFAULT to_char(now() AT TIME ZONE 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') NOT NULL,
	CONSTRAINT "crm_member_roles_organization_id_user_id_pk" PRIMARY KEY("organization_id","user_id")
);
--> statement-breakpoint
CREATE TABLE "crm_settings" (
	"organization_id" text PRIMARY KEY NOT NULL,
	"auto_upload_enabled" boolean DEFAULT false NOT NULL,
	"upload_schedule" text DEFAULT 'hourly' NOT NULL,
	"auto_assignment_mode" text DEFAULT 'off' NOT NULL,
	"first_contact_sla_minutes" integer DEFAULT 60 NOT NULL,
	"reporting_currency" text DEFAULT 'USD' NOT NULL,
	"updated_at" text DEFAULT to_char(now() AT TIME ZONE 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') NOT NULL
);
--> statement-breakpoint
CREATE TABLE "exchange_rates" (
	"id" text PRIMARY KEY NOT NULL,
	"base_currency" text NOT NULL,
	"quote_currency" text NOT NULL,
	"rate_date" text NOT NULL,
	"rate" real NOT NULL,
	"source" text NOT NULL,
	"fetched_at" text NOT NULL
);
--> statement-breakpoint
CREATE TABLE "google_ads_client_accounts" (
	"id" text PRIMARY KEY NOT NULL,
	"organization_id" text NOT NULL,
	"manager_account_id" text,
	"customer_id" text NOT NULL,
	"descriptive_name" text,
	"currency_code" text NOT NULL,
	"time_zone" text NOT NULL,
	"status" text DEFAULT 'unknown' NOT NULL,
	"last_synced_at" text,
	"created_at" text DEFAULT to_char(now() AT TIME ZONE 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') NOT NULL,
	"updated_at" text DEFAULT to_char(now() AT TIME ZONE 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') NOT NULL
);
--> statement-breakpoint
CREATE TABLE "google_ads_manager_accounts" (
	"id" text PRIMARY KEY NOT NULL,
	"organization_id" text NOT NULL,
	"oauth_connection_id" text NOT NULL,
	"customer_id" text NOT NULL,
	"descriptive_name" text,
	"currency_code" text,
	"time_zone" text,
	"status" text DEFAULT 'unknown' NOT NULL,
	"last_synced_at" text,
	"created_at" text DEFAULT to_char(now() AT TIME ZONE 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') NOT NULL,
	"updated_at" text DEFAULT to_char(now() AT TIME ZONE 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') NOT NULL
);
--> statement-breakpoint
CREATE TABLE "google_oauth_connections" (
	"id" text PRIMARY KEY NOT NULL,
	"organization_id" text NOT NULL,
	"auth_account_id" text NOT NULL,
	"connected_by_user_id" text NOT NULL,
	"google_account_email" text,
	"revoked_at" text,
	"created_at" text DEFAULT to_char(now() AT TIME ZONE 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') NOT NULL,
	"updated_at" text DEFAULT to_char(now() AT TIME ZONE 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') NOT NULL
);
--> statement-breakpoint
CREATE TABLE "lead_assignments" (
	"id" text PRIMARY KEY NOT NULL,
	"organization_id" text NOT NULL,
	"lead_id" text NOT NULL,
	"sales_rep_id" text NOT NULL,
	"method" text NOT NULL,
	"assigned_by_user_id" text,
	"assigned_at" text NOT NULL,
	"unassigned_at" text
);
--> statement-breakpoint
CREATE TABLE "lead_attribution" (
	"id" text PRIMARY KEY NOT NULL,
	"organization_id" text NOT NULL,
	"lead_id" text NOT NULL,
	"is_credited" boolean DEFAULT false NOT NULL,
	"client_account_id" text,
	"campaign_id" text,
	"ad_group_id" text,
	"ad_id" text,
	"google_customer_id" text,
	"google_campaign_id" text,
	"google_ad_group_id" text,
	"google_ad_id" text,
	"keyword" text,
	"match_type" text,
	"search_term" text,
	"gclid" text,
	"gbraid" text,
	"wbraid" text,
	"device" text,
	"location" text,
	"landing_page_url" text,
	"utm_source" text,
	"utm_medium" text,
	"utm_campaign" text,
	"clicked_at" text,
	"created_at" text DEFAULT to_char(now() AT TIME ZONE 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') NOT NULL
);
--> statement-breakpoint
CREATE TABLE "lead_followups" (
	"id" text PRIMARY KEY NOT NULL,
	"organization_id" text NOT NULL,
	"lead_id" text NOT NULL,
	"sales_rep_id" text,
	"type" text NOT NULL,
	"due_at" text,
	"completed_at" text,
	"outcome" text,
	"notes" text,
	"created_by_user_id" text,
	"created_at" text DEFAULT to_char(now() AT TIME ZONE 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') NOT NULL
);
--> statement-breakpoint
CREATE TABLE "lead_notes" (
	"id" text PRIMARY KEY NOT NULL,
	"organization_id" text NOT NULL,
	"lead_id" text NOT NULL,
	"author_user_id" text,
	"body" text NOT NULL,
	"created_at" text DEFAULT to_char(now() AT TIME ZONE 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') NOT NULL
);
--> statement-breakpoint
CREATE TABLE "lead_score_factors" (
	"lead_score_id" text NOT NULL,
	"factor" text NOT NULL,
	"points" integer NOT NULL,
	CONSTRAINT "lead_score_factors_lead_score_id_factor_pk" PRIMARY KEY("lead_score_id","factor")
);
--> statement-breakpoint
CREATE TABLE "lead_scores" (
	"id" text PRIMARY KEY NOT NULL,
	"organization_id" text NOT NULL,
	"lead_id" text NOT NULL,
	"score" integer NOT NULL,
	"band" text NOT NULL,
	"is_current" boolean DEFAULT true NOT NULL,
	"computed_at" text NOT NULL
);
--> statement-breakpoint
CREATE TABLE "lead_scoring_weights" (
	"organization_id" text NOT NULL,
	"factor" text NOT NULL,
	"points" integer NOT NULL,
	"updated_by_user_id" text,
	"updated_at" text DEFAULT to_char(now() AT TIME ZONE 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') NOT NULL,
	CONSTRAINT "lead_scoring_weights_organization_id_factor_pk" PRIMARY KEY("organization_id","factor")
);
--> statement-breakpoint
CREATE TABLE "lead_status_history" (
	"id" text PRIMARY KEY NOT NULL,
	"organization_id" text NOT NULL,
	"lead_id" text NOT NULL,
	"from_status" text,
	"to_status" text NOT NULL,
	"changed_by_user_id" text,
	"changed_at" text NOT NULL
);
--> statement-breakpoint
CREATE TABLE "leads" (
	"id" text PRIMARY KEY NOT NULL,
	"organization_id" text NOT NULL,
	"client_account_id" text,
	"source_ref" text NOT NULL,
	"full_name" text,
	"email" text,
	"phone" text,
	"status" text DEFAULT 'new' NOT NULL,
	"service_match" boolean,
	"budget_qualified" boolean,
	"ad_user_data_consent" text DEFAULT 'unspecified' NOT NULL,
	"first_contacted_at" text,
	"last_contacted_at" text,
	"created_at" text DEFAULT to_char(now() AT TIME ZONE 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') NOT NULL,
	"updated_at" text DEFAULT to_char(now() AT TIME ZONE 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') NOT NULL
);
--> statement-breakpoint
CREATE TABLE "notification_preferences" (
	"organization_id" text NOT NULL,
	"user_id" text NOT NULL,
	"event" text NOT NULL,
	"in_app" boolean DEFAULT true NOT NULL,
	"email" boolean DEFAULT false NOT NULL,
	"updated_at" text DEFAULT to_char(now() AT TIME ZONE 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') NOT NULL,
	CONSTRAINT "notification_preferences_organization_id_user_id_event_pk" PRIMARY KEY("organization_id","user_id","event")
);
--> statement-breakpoint
CREATE TABLE "notifications" (
	"id" text PRIMARY KEY NOT NULL,
	"organization_id" text NOT NULL,
	"user_id" text NOT NULL,
	"event" text NOT NULL,
	"title" text NOT NULL,
	"lead_id" text,
	"alert_id" text,
	"read_at" text,
	"emailed_at" text,
	"created_at" text DEFAULT to_char(now() AT TIME ZONE 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') NOT NULL
);
--> statement-breakpoint
CREATE TABLE "offline_conversion_queue" (
	"id" text PRIMARY KEY NOT NULL,
	"organization_id" text NOT NULL,
	"lead_id" text NOT NULL,
	"client_account_id" text NOT NULL,
	"conversion_action_id" text NOT NULL,
	"status_history_id" text,
	"trigger" text NOT NULL,
	"order_id" text NOT NULL,
	"gclid" text,
	"gbraid" text,
	"wbraid" text,
	"hashed_email" text,
	"hashed_phone" text,
	"ad_user_data_consent" text NOT NULL,
	"conversion_at" text NOT NULL,
	"value_micros" bigint,
	"currency_code" text NOT NULL,
	"status" text DEFAULT 'pending' NOT NULL,
	"attempt_count" integer DEFAULT 0 NOT NULL,
	"next_attempt_at" text,
	"lease_expires_at" text,
	"last_error_code" text,
	"last_error_message" text,
	"uploaded_at" text,
	"created_at" text DEFAULT to_char(now() AT TIME ZONE 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') NOT NULL,
	"updated_at" text DEFAULT to_char(now() AT TIME ZONE 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') NOT NULL
);
--> statement-breakpoint
CREATE TABLE "offline_conversion_upload_logs" (
	"id" text PRIMARY KEY NOT NULL,
	"organization_id" text NOT NULL,
	"queue_id" text NOT NULL,
	"attempt_number" integer NOT NULL,
	"outcome" text NOT NULL,
	"google_job_id" text,
	"http_status" integer,
	"error_code" text,
	"error_message" text,
	"triggered_by_user_id" text,
	"created_at" text DEFAULT to_char(now() AT TIME ZONE 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') NOT NULL
);
--> statement-breakpoint
CREATE TABLE "sales_opportunities" (
	"id" text PRIMARY KEY NOT NULL,
	"organization_id" text NOT NULL,
	"lead_id" text NOT NULL,
	"sales_rep_id" text,
	"stage" text DEFAULT 'open' NOT NULL,
	"deal_value_micros" bigint,
	"currency_code" text NOT NULL,
	"opened_at" text NOT NULL,
	"closed_at" text,
	"updated_at" text DEFAULT to_char(now() AT TIME ZONE 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') NOT NULL
);
--> statement-breakpoint
CREATE TABLE "sales_rep_client_accounts" (
	"sales_rep_id" text NOT NULL,
	"client_account_id" text NOT NULL,
	"organization_id" text NOT NULL,
	CONSTRAINT "sales_rep_client_accounts_sales_rep_id_client_account_id_pk" PRIMARY KEY("sales_rep_id","client_account_id")
);
--> statement-breakpoint
CREATE TABLE "sales_representatives" (
	"id" text PRIMARY KEY NOT NULL,
	"organization_id" text NOT NULL,
	"user_id" text,
	"team_id" text,
	"display_name" text NOT NULL,
	"email" text,
	"is_active" boolean DEFAULT true NOT NULL,
	"last_auto_assigned_at" text,
	"created_at" text DEFAULT to_char(now() AT TIME ZONE 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') NOT NULL,
	"updated_at" text DEFAULT to_char(now() AT TIME ZONE 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') NOT NULL
);
--> statement-breakpoint
CREATE TABLE "sales_revenue" (
	"id" text PRIMARY KEY NOT NULL,
	"organization_id" text NOT NULL,
	"lead_id" text NOT NULL,
	"opportunity_id" text,
	"sales_rep_id" text,
	"amount_micros" bigint NOT NULL,
	"currency_code" text NOT NULL,
	"recognized_at" text NOT NULL,
	"source" text NOT NULL,
	"external_ref" text,
	"created_by_user_id" text,
	"created_at" text DEFAULT to_char(now() AT TIME ZONE 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') NOT NULL
);
--> statement-breakpoint
CREATE TABLE "sales_teams" (
	"id" text PRIMARY KEY NOT NULL,
	"organization_id" text NOT NULL,
	"name" text NOT NULL,
	"created_at" text DEFAULT to_char(now() AT TIME ZONE 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') NOT NULL
);
--> statement-breakpoint
CREATE TABLE "tracking_health" (
	"id" text PRIMARY KEY NOT NULL,
	"organization_id" text NOT NULL,
	"client_account_id" text NOT NULL,
	"check_type" text NOT NULL,
	"status" text NOT NULL,
	"metric_value" real,
	"detail" text,
	"checked_at" text NOT NULL
);
--> statement-breakpoint
ALTER TABLE "ad_groups" ADD CONSTRAINT "ad_groups_organization_id_organization_id_fk" FOREIGN KEY ("organization_id") REFERENCES "public"."organization"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "ad_groups" ADD CONSTRAINT "ad_groups_campaign_id_campaigns_id_fk" FOREIGN KEY ("campaign_id") REFERENCES "public"."campaigns"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "ads" ADD CONSTRAINT "ads_organization_id_organization_id_fk" FOREIGN KEY ("organization_id") REFERENCES "public"."organization"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "ads" ADD CONSTRAINT "ads_ad_group_id_ad_groups_id_fk" FOREIGN KEY ("ad_group_id") REFERENCES "public"."ad_groups"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "agency_alerts" ADD CONSTRAINT "agency_alerts_organization_id_organization_id_fk" FOREIGN KEY ("organization_id") REFERENCES "public"."organization"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "agency_alerts" ADD CONSTRAINT "agency_alerts_client_account_id_google_ads_client_accounts_id_fk" FOREIGN KEY ("client_account_id") REFERENCES "public"."google_ads_client_accounts"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "agency_alerts" ADD CONSTRAINT "agency_alerts_campaign_id_campaigns_id_fk" FOREIGN KEY ("campaign_id") REFERENCES "public"."campaigns"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "agency_alerts" ADD CONSTRAINT "agency_alerts_lead_id_leads_id_fk" FOREIGN KEY ("lead_id") REFERENCES "public"."leads"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "agency_alerts" ADD CONSTRAINT "agency_alerts_offline_conversion_id_offline_conversion_queue_id_fk" FOREIGN KEY ("offline_conversion_id") REFERENCES "public"."offline_conversion_queue"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "agency_alerts" ADD CONSTRAINT "agency_alerts_acknowledged_by_user_id_user_id_fk" FOREIGN KEY ("acknowledged_by_user_id") REFERENCES "public"."user"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "audit_logs" ADD CONSTRAINT "audit_logs_organization_id_organization_id_fk" FOREIGN KEY ("organization_id") REFERENCES "public"."organization"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "audit_logs" ADD CONSTRAINT "audit_logs_actor_user_id_user_id_fk" FOREIGN KEY ("actor_user_id") REFERENCES "public"."user"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "campaign_daily_metrics" ADD CONSTRAINT "campaign_daily_metrics_organization_id_organization_id_fk" FOREIGN KEY ("organization_id") REFERENCES "public"."organization"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "campaign_daily_metrics" ADD CONSTRAINT "campaign_daily_metrics_campaign_id_campaigns_id_fk" FOREIGN KEY ("campaign_id") REFERENCES "public"."campaigns"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "campaigns" ADD CONSTRAINT "campaigns_organization_id_organization_id_fk" FOREIGN KEY ("organization_id") REFERENCES "public"."organization"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "campaigns" ADD CONSTRAINT "campaigns_client_account_id_google_ads_client_accounts_id_fk" FOREIGN KEY ("client_account_id") REFERENCES "public"."google_ads_client_accounts"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "conversion_actions" ADD CONSTRAINT "conversion_actions_organization_id_organization_id_fk" FOREIGN KEY ("organization_id") REFERENCES "public"."organization"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "conversion_actions" ADD CONSTRAINT "conversion_actions_client_account_id_google_ads_client_accounts_id_fk" FOREIGN KEY ("client_account_id") REFERENCES "public"."google_ads_client_accounts"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "conversion_mappings" ADD CONSTRAINT "conversion_mappings_organization_id_organization_id_fk" FOREIGN KEY ("organization_id") REFERENCES "public"."organization"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "conversion_mappings" ADD CONSTRAINT "conversion_mappings_client_account_id_google_ads_client_accounts_id_fk" FOREIGN KEY ("client_account_id") REFERENCES "public"."google_ads_client_accounts"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "conversion_mappings" ADD CONSTRAINT "conversion_mappings_conversion_action_id_conversion_actions_id_fk" FOREIGN KEY ("conversion_action_id") REFERENCES "public"."conversion_actions"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "crm_member_roles" ADD CONSTRAINT "crm_member_roles_organization_id_organization_id_fk" FOREIGN KEY ("organization_id") REFERENCES "public"."organization"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "crm_member_roles" ADD CONSTRAINT "crm_member_roles_user_id_user_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."user"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "crm_settings" ADD CONSTRAINT "crm_settings_organization_id_organization_id_fk" FOREIGN KEY ("organization_id") REFERENCES "public"."organization"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "google_ads_client_accounts" ADD CONSTRAINT "google_ads_client_accounts_organization_id_organization_id_fk" FOREIGN KEY ("organization_id") REFERENCES "public"."organization"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "google_ads_client_accounts" ADD CONSTRAINT "google_ads_client_accounts_manager_account_id_google_ads_manager_accounts_id_fk" FOREIGN KEY ("manager_account_id") REFERENCES "public"."google_ads_manager_accounts"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "google_ads_manager_accounts" ADD CONSTRAINT "google_ads_manager_accounts_organization_id_organization_id_fk" FOREIGN KEY ("organization_id") REFERENCES "public"."organization"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "google_ads_manager_accounts" ADD CONSTRAINT "google_ads_manager_accounts_oauth_connection_id_google_oauth_connections_id_fk" FOREIGN KEY ("oauth_connection_id") REFERENCES "public"."google_oauth_connections"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "google_oauth_connections" ADD CONSTRAINT "google_oauth_connections_organization_id_organization_id_fk" FOREIGN KEY ("organization_id") REFERENCES "public"."organization"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "google_oauth_connections" ADD CONSTRAINT "google_oauth_connections_auth_account_id_account_id_fk" FOREIGN KEY ("auth_account_id") REFERENCES "public"."account"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "google_oauth_connections" ADD CONSTRAINT "google_oauth_connections_connected_by_user_id_user_id_fk" FOREIGN KEY ("connected_by_user_id") REFERENCES "public"."user"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "lead_assignments" ADD CONSTRAINT "lead_assignments_organization_id_organization_id_fk" FOREIGN KEY ("organization_id") REFERENCES "public"."organization"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "lead_assignments" ADD CONSTRAINT "lead_assignments_lead_id_leads_id_fk" FOREIGN KEY ("lead_id") REFERENCES "public"."leads"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "lead_assignments" ADD CONSTRAINT "lead_assignments_sales_rep_id_sales_representatives_id_fk" FOREIGN KEY ("sales_rep_id") REFERENCES "public"."sales_representatives"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "lead_assignments" ADD CONSTRAINT "lead_assignments_assigned_by_user_id_user_id_fk" FOREIGN KEY ("assigned_by_user_id") REFERENCES "public"."user"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "lead_attribution" ADD CONSTRAINT "lead_attribution_organization_id_organization_id_fk" FOREIGN KEY ("organization_id") REFERENCES "public"."organization"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "lead_attribution" ADD CONSTRAINT "lead_attribution_lead_id_leads_id_fk" FOREIGN KEY ("lead_id") REFERENCES "public"."leads"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "lead_attribution" ADD CONSTRAINT "lead_attribution_client_account_id_google_ads_client_accounts_id_fk" FOREIGN KEY ("client_account_id") REFERENCES "public"."google_ads_client_accounts"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "lead_attribution" ADD CONSTRAINT "lead_attribution_campaign_id_campaigns_id_fk" FOREIGN KEY ("campaign_id") REFERENCES "public"."campaigns"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "lead_attribution" ADD CONSTRAINT "lead_attribution_ad_group_id_ad_groups_id_fk" FOREIGN KEY ("ad_group_id") REFERENCES "public"."ad_groups"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "lead_attribution" ADD CONSTRAINT "lead_attribution_ad_id_ads_id_fk" FOREIGN KEY ("ad_id") REFERENCES "public"."ads"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "lead_followups" ADD CONSTRAINT "lead_followups_organization_id_organization_id_fk" FOREIGN KEY ("organization_id") REFERENCES "public"."organization"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "lead_followups" ADD CONSTRAINT "lead_followups_lead_id_leads_id_fk" FOREIGN KEY ("lead_id") REFERENCES "public"."leads"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "lead_followups" ADD CONSTRAINT "lead_followups_sales_rep_id_sales_representatives_id_fk" FOREIGN KEY ("sales_rep_id") REFERENCES "public"."sales_representatives"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "lead_followups" ADD CONSTRAINT "lead_followups_created_by_user_id_user_id_fk" FOREIGN KEY ("created_by_user_id") REFERENCES "public"."user"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "lead_notes" ADD CONSTRAINT "lead_notes_organization_id_organization_id_fk" FOREIGN KEY ("organization_id") REFERENCES "public"."organization"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "lead_notes" ADD CONSTRAINT "lead_notes_lead_id_leads_id_fk" FOREIGN KEY ("lead_id") REFERENCES "public"."leads"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "lead_notes" ADD CONSTRAINT "lead_notes_author_user_id_user_id_fk" FOREIGN KEY ("author_user_id") REFERENCES "public"."user"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "lead_score_factors" ADD CONSTRAINT "lead_score_factors_lead_score_id_lead_scores_id_fk" FOREIGN KEY ("lead_score_id") REFERENCES "public"."lead_scores"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "lead_scores" ADD CONSTRAINT "lead_scores_organization_id_organization_id_fk" FOREIGN KEY ("organization_id") REFERENCES "public"."organization"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "lead_scores" ADD CONSTRAINT "lead_scores_lead_id_leads_id_fk" FOREIGN KEY ("lead_id") REFERENCES "public"."leads"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "lead_scoring_weights" ADD CONSTRAINT "lead_scoring_weights_organization_id_organization_id_fk" FOREIGN KEY ("organization_id") REFERENCES "public"."organization"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "lead_scoring_weights" ADD CONSTRAINT "lead_scoring_weights_updated_by_user_id_user_id_fk" FOREIGN KEY ("updated_by_user_id") REFERENCES "public"."user"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "lead_status_history" ADD CONSTRAINT "lead_status_history_organization_id_organization_id_fk" FOREIGN KEY ("organization_id") REFERENCES "public"."organization"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "lead_status_history" ADD CONSTRAINT "lead_status_history_lead_id_leads_id_fk" FOREIGN KEY ("lead_id") REFERENCES "public"."leads"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "lead_status_history" ADD CONSTRAINT "lead_status_history_changed_by_user_id_user_id_fk" FOREIGN KEY ("changed_by_user_id") REFERENCES "public"."user"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "leads" ADD CONSTRAINT "leads_organization_id_organization_id_fk" FOREIGN KEY ("organization_id") REFERENCES "public"."organization"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "leads" ADD CONSTRAINT "leads_client_account_id_google_ads_client_accounts_id_fk" FOREIGN KEY ("client_account_id") REFERENCES "public"."google_ads_client_accounts"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "notification_preferences" ADD CONSTRAINT "notification_preferences_organization_id_organization_id_fk" FOREIGN KEY ("organization_id") REFERENCES "public"."organization"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "notification_preferences" ADD CONSTRAINT "notification_preferences_user_id_user_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."user"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "notifications" ADD CONSTRAINT "notifications_organization_id_organization_id_fk" FOREIGN KEY ("organization_id") REFERENCES "public"."organization"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "notifications" ADD CONSTRAINT "notifications_user_id_user_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."user"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "notifications" ADD CONSTRAINT "notifications_lead_id_leads_id_fk" FOREIGN KEY ("lead_id") REFERENCES "public"."leads"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "notifications" ADD CONSTRAINT "notifications_alert_id_agency_alerts_id_fk" FOREIGN KEY ("alert_id") REFERENCES "public"."agency_alerts"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "offline_conversion_queue" ADD CONSTRAINT "offline_conversion_queue_organization_id_organization_id_fk" FOREIGN KEY ("organization_id") REFERENCES "public"."organization"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "offline_conversion_queue" ADD CONSTRAINT "offline_conversion_queue_lead_id_leads_id_fk" FOREIGN KEY ("lead_id") REFERENCES "public"."leads"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "offline_conversion_queue" ADD CONSTRAINT "offline_conversion_queue_client_account_id_google_ads_client_accounts_id_fk" FOREIGN KEY ("client_account_id") REFERENCES "public"."google_ads_client_accounts"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "offline_conversion_queue" ADD CONSTRAINT "offline_conversion_queue_conversion_action_id_conversion_actions_id_fk" FOREIGN KEY ("conversion_action_id") REFERENCES "public"."conversion_actions"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "offline_conversion_queue" ADD CONSTRAINT "offline_conversion_queue_status_history_id_lead_status_history_id_fk" FOREIGN KEY ("status_history_id") REFERENCES "public"."lead_status_history"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "offline_conversion_upload_logs" ADD CONSTRAINT "offline_conversion_upload_logs_organization_id_organization_id_fk" FOREIGN KEY ("organization_id") REFERENCES "public"."organization"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "offline_conversion_upload_logs" ADD CONSTRAINT "offline_conversion_upload_logs_queue_id_offline_conversion_queue_id_fk" FOREIGN KEY ("queue_id") REFERENCES "public"."offline_conversion_queue"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "offline_conversion_upload_logs" ADD CONSTRAINT "offline_conversion_upload_logs_triggered_by_user_id_user_id_fk" FOREIGN KEY ("triggered_by_user_id") REFERENCES "public"."user"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "sales_opportunities" ADD CONSTRAINT "sales_opportunities_organization_id_organization_id_fk" FOREIGN KEY ("organization_id") REFERENCES "public"."organization"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "sales_opportunities" ADD CONSTRAINT "sales_opportunities_lead_id_leads_id_fk" FOREIGN KEY ("lead_id") REFERENCES "public"."leads"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "sales_opportunities" ADD CONSTRAINT "sales_opportunities_sales_rep_id_sales_representatives_id_fk" FOREIGN KEY ("sales_rep_id") REFERENCES "public"."sales_representatives"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "sales_rep_client_accounts" ADD CONSTRAINT "sales_rep_client_accounts_sales_rep_id_sales_representatives_id_fk" FOREIGN KEY ("sales_rep_id") REFERENCES "public"."sales_representatives"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "sales_rep_client_accounts" ADD CONSTRAINT "sales_rep_client_accounts_client_account_id_google_ads_client_accounts_id_fk" FOREIGN KEY ("client_account_id") REFERENCES "public"."google_ads_client_accounts"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "sales_rep_client_accounts" ADD CONSTRAINT "sales_rep_client_accounts_organization_id_organization_id_fk" FOREIGN KEY ("organization_id") REFERENCES "public"."organization"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "sales_representatives" ADD CONSTRAINT "sales_representatives_organization_id_organization_id_fk" FOREIGN KEY ("organization_id") REFERENCES "public"."organization"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "sales_representatives" ADD CONSTRAINT "sales_representatives_user_id_user_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."user"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "sales_representatives" ADD CONSTRAINT "sales_representatives_team_id_sales_teams_id_fk" FOREIGN KEY ("team_id") REFERENCES "public"."sales_teams"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "sales_revenue" ADD CONSTRAINT "sales_revenue_organization_id_organization_id_fk" FOREIGN KEY ("organization_id") REFERENCES "public"."organization"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "sales_revenue" ADD CONSTRAINT "sales_revenue_lead_id_leads_id_fk" FOREIGN KEY ("lead_id") REFERENCES "public"."leads"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "sales_revenue" ADD CONSTRAINT "sales_revenue_opportunity_id_sales_opportunities_id_fk" FOREIGN KEY ("opportunity_id") REFERENCES "public"."sales_opportunities"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "sales_revenue" ADD CONSTRAINT "sales_revenue_sales_rep_id_sales_representatives_id_fk" FOREIGN KEY ("sales_rep_id") REFERENCES "public"."sales_representatives"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "sales_revenue" ADD CONSTRAINT "sales_revenue_created_by_user_id_user_id_fk" FOREIGN KEY ("created_by_user_id") REFERENCES "public"."user"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "sales_teams" ADD CONSTRAINT "sales_teams_organization_id_organization_id_fk" FOREIGN KEY ("organization_id") REFERENCES "public"."organization"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "tracking_health" ADD CONSTRAINT "tracking_health_organization_id_organization_id_fk" FOREIGN KEY ("organization_id") REFERENCES "public"."organization"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "tracking_health" ADD CONSTRAINT "tracking_health_client_account_id_google_ads_client_accounts_id_fk" FOREIGN KEY ("client_account_id") REFERENCES "public"."google_ads_client_accounts"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
CREATE UNIQUE INDEX "ad_groups_campaign_google_idx" ON "ad_groups" USING btree ("campaign_id","google_ad_group_id");--> statement-breakpoint
CREATE INDEX "ad_groups_org_idx" ON "ad_groups" USING btree ("organization_id");--> statement-breakpoint
CREATE UNIQUE INDEX "ads_ad_group_google_idx" ON "ads" USING btree ("ad_group_id","google_ad_id");--> statement-breakpoint
CREATE INDEX "ads_org_idx" ON "ads" USING btree ("organization_id");--> statement-breakpoint
CREATE UNIQUE INDEX "agency_alerts_open_dedupe_idx" ON "agency_alerts" USING btree ("organization_id","dedupe_key") WHERE "agency_alerts"."resolved_at" IS NULL;--> statement-breakpoint
CREATE INDEX "agency_alerts_org_created_idx" ON "agency_alerts" USING btree ("organization_id","created_at");--> statement-breakpoint
CREATE INDEX "audit_logs_org_created_idx" ON "audit_logs" USING btree ("organization_id","created_at");--> statement-breakpoint
CREATE INDEX "audit_logs_entity_idx" ON "audit_logs" USING btree ("entity_type","entity_id");--> statement-breakpoint
CREATE UNIQUE INDEX "campaign_daily_metrics_campaign_date_device_idx" ON "campaign_daily_metrics" USING btree ("campaign_id","date","device");--> statement-breakpoint
CREATE INDEX "campaign_daily_metrics_org_date_idx" ON "campaign_daily_metrics" USING btree ("organization_id","date");--> statement-breakpoint
CREATE UNIQUE INDEX "campaigns_account_google_idx" ON "campaigns" USING btree ("client_account_id","google_campaign_id");--> statement-breakpoint
CREATE INDEX "campaigns_org_idx" ON "campaigns" USING btree ("organization_id");--> statement-breakpoint
CREATE UNIQUE INDEX "conversion_actions_account_google_idx" ON "conversion_actions" USING btree ("client_account_id","google_conversion_action_id");--> statement-breakpoint
CREATE UNIQUE INDEX "conversion_mappings_account_trigger_idx" ON "conversion_mappings" USING btree ("client_account_id","trigger");--> statement-breakpoint
CREATE UNIQUE INDEX "exchange_rates_pair_date_idx" ON "exchange_rates" USING btree ("base_currency","quote_currency","rate_date");--> statement-breakpoint
CREATE UNIQUE INDEX "google_ads_client_accounts_org_customer_idx" ON "google_ads_client_accounts" USING btree ("organization_id","customer_id");--> statement-breakpoint
CREATE INDEX "google_ads_client_accounts_manager_idx" ON "google_ads_client_accounts" USING btree ("manager_account_id");--> statement-breakpoint
CREATE UNIQUE INDEX "google_ads_manager_accounts_org_customer_idx" ON "google_ads_manager_accounts" USING btree ("organization_id","customer_id");--> statement-breakpoint
CREATE UNIQUE INDEX "google_oauth_connections_org_account_idx" ON "google_oauth_connections" USING btree ("organization_id","auth_account_id");--> statement-breakpoint
CREATE UNIQUE INDEX "lead_assignments_open_idx" ON "lead_assignments" USING btree ("lead_id") WHERE "lead_assignments"."unassigned_at" IS NULL;--> statement-breakpoint
CREATE INDEX "lead_assignments_rep_idx" ON "lead_assignments" USING btree ("sales_rep_id","assigned_at");--> statement-breakpoint
CREATE UNIQUE INDEX "lead_attribution_credited_idx" ON "lead_attribution" USING btree ("lead_id") WHERE "lead_attribution"."is_credited" = true;--> statement-breakpoint
CREATE INDEX "lead_attribution_lead_idx" ON "lead_attribution" USING btree ("lead_id");--> statement-breakpoint
CREATE INDEX "lead_attribution_campaign_idx" ON "lead_attribution" USING btree ("campaign_id");--> statement-breakpoint
CREATE INDEX "lead_attribution_gclid_idx" ON "lead_attribution" USING btree ("gclid");--> statement-breakpoint
CREATE INDEX "lead_followups_lead_idx" ON "lead_followups" USING btree ("lead_id","created_at");--> statement-breakpoint
CREATE INDEX "lead_followups_org_due_idx" ON "lead_followups" USING btree ("organization_id","completed_at","due_at");--> statement-breakpoint
CREATE INDEX "lead_followups_rep_idx" ON "lead_followups" USING btree ("sales_rep_id","due_at");--> statement-breakpoint
CREATE INDEX "lead_notes_lead_idx" ON "lead_notes" USING btree ("lead_id","created_at");--> statement-breakpoint
CREATE UNIQUE INDEX "lead_scores_current_idx" ON "lead_scores" USING btree ("lead_id") WHERE "lead_scores"."is_current" = true;--> statement-breakpoint
CREATE INDEX "lead_scores_lead_idx" ON "lead_scores" USING btree ("lead_id","computed_at");--> statement-breakpoint
CREATE INDEX "lead_scores_org_band_idx" ON "lead_scores" USING btree ("organization_id","is_current","band");--> statement-breakpoint
CREATE INDEX "lead_status_history_lead_idx" ON "lead_status_history" USING btree ("lead_id","changed_at");--> statement-breakpoint
CREATE INDEX "lead_status_history_org_to_idx" ON "lead_status_history" USING btree ("organization_id","to_status","changed_at");--> statement-breakpoint
CREATE UNIQUE INDEX "leads_org_source_ref_idx" ON "leads" USING btree ("organization_id","source_ref");--> statement-breakpoint
CREATE INDEX "leads_org_created_idx" ON "leads" USING btree ("organization_id","created_at");--> statement-breakpoint
CREATE INDEX "leads_org_status_idx" ON "leads" USING btree ("organization_id","status");--> statement-breakpoint
CREATE INDEX "leads_client_account_idx" ON "leads" USING btree ("client_account_id");--> statement-breakpoint
CREATE INDEX "notifications_user_idx" ON "notifications" USING btree ("user_id","read_at","created_at");--> statement-breakpoint
CREATE UNIQUE INDEX "offline_conversion_queue_action_order_idx" ON "offline_conversion_queue" USING btree ("conversion_action_id","order_id");--> statement-breakpoint
CREATE INDEX "offline_conversion_queue_due_idx" ON "offline_conversion_queue" USING btree ("status","next_attempt_at");--> statement-breakpoint
CREATE INDEX "offline_conversion_queue_org_status_idx" ON "offline_conversion_queue" USING btree ("organization_id","status");--> statement-breakpoint
CREATE INDEX "offline_conversion_queue_lead_idx" ON "offline_conversion_queue" USING btree ("lead_id");--> statement-breakpoint
CREATE UNIQUE INDEX "offline_conversion_upload_logs_attempt_idx" ON "offline_conversion_upload_logs" USING btree ("queue_id","attempt_number");--> statement-breakpoint
CREATE INDEX "offline_conversion_upload_logs_org_created_idx" ON "offline_conversion_upload_logs" USING btree ("organization_id","created_at");--> statement-breakpoint
CREATE INDEX "sales_opportunities_lead_idx" ON "sales_opportunities" USING btree ("lead_id");--> statement-breakpoint
CREATE INDEX "sales_opportunities_org_stage_idx" ON "sales_opportunities" USING btree ("organization_id","stage");--> statement-breakpoint
CREATE INDEX "sales_rep_client_accounts_account_idx" ON "sales_rep_client_accounts" USING btree ("client_account_id");--> statement-breakpoint
CREATE UNIQUE INDEX "sales_representatives_org_user_idx" ON "sales_representatives" USING btree ("organization_id","user_id");--> statement-breakpoint
CREATE INDEX "sales_representatives_team_idx" ON "sales_representatives" USING btree ("team_id");--> statement-breakpoint
CREATE UNIQUE INDEX "sales_revenue_org_external_idx" ON "sales_revenue" USING btree ("organization_id","external_ref");--> statement-breakpoint
CREATE INDEX "sales_revenue_lead_idx" ON "sales_revenue" USING btree ("lead_id");--> statement-breakpoint
CREATE INDEX "sales_revenue_org_recognized_idx" ON "sales_revenue" USING btree ("organization_id","recognized_at");--> statement-breakpoint
CREATE UNIQUE INDEX "sales_teams_org_name_idx" ON "sales_teams" USING btree ("organization_id","name");--> statement-breakpoint
CREATE INDEX "tracking_health_account_check_idx" ON "tracking_health" USING btree ("client_account_id","check_type","checked_at");