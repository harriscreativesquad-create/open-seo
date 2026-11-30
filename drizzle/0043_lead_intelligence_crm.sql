CREATE TABLE `ad_groups` (
	`id` text PRIMARY KEY NOT NULL,
	`organization_id` text NOT NULL,
	`campaign_id` text NOT NULL,
	`google_ad_group_id` text NOT NULL,
	`name` text NOT NULL,
	`status` text NOT NULL,
	`created_at` text DEFAULT (current_timestamp) NOT NULL,
	`updated_at` text DEFAULT (current_timestamp) NOT NULL,
	FOREIGN KEY (`organization_id`) REFERENCES `organization`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`campaign_id`) REFERENCES `campaigns`(`id`) ON UPDATE no action ON DELETE cascade
);
--> statement-breakpoint
CREATE UNIQUE INDEX `ad_groups_campaign_google_idx` ON `ad_groups` (`campaign_id`,`google_ad_group_id`);--> statement-breakpoint
CREATE INDEX `ad_groups_org_idx` ON `ad_groups` (`organization_id`);--> statement-breakpoint
CREATE TABLE `ads` (
	`id` text PRIMARY KEY NOT NULL,
	`organization_id` text NOT NULL,
	`ad_group_id` text NOT NULL,
	`google_ad_id` text NOT NULL,
	`ad_type` text,
	`status` text NOT NULL,
	`created_at` text DEFAULT (current_timestamp) NOT NULL,
	`updated_at` text DEFAULT (current_timestamp) NOT NULL,
	FOREIGN KEY (`organization_id`) REFERENCES `organization`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`ad_group_id`) REFERENCES `ad_groups`(`id`) ON UPDATE no action ON DELETE cascade
);
--> statement-breakpoint
CREATE UNIQUE INDEX `ads_ad_group_google_idx` ON `ads` (`ad_group_id`,`google_ad_id`);--> statement-breakpoint
CREATE INDEX `ads_org_idx` ON `ads` (`organization_id`);--> statement-breakpoint
CREATE TABLE `agency_alerts` (
	`id` text PRIMARY KEY NOT NULL,
	`organization_id` text NOT NULL,
	`type` text NOT NULL,
	`severity` text NOT NULL,
	`title` text NOT NULL,
	`detail` text,
	`dedupe_key` text NOT NULL,
	`client_account_id` text,
	`campaign_id` text,
	`lead_id` text,
	`offline_conversion_id` text,
	`resolved_at` text,
	`acknowledged_by_user_id` text,
	`created_at` text DEFAULT (current_timestamp) NOT NULL,
	`updated_at` text DEFAULT (current_timestamp) NOT NULL,
	FOREIGN KEY (`organization_id`) REFERENCES `organization`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`client_account_id`) REFERENCES `google_ads_client_accounts`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`campaign_id`) REFERENCES `campaigns`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`lead_id`) REFERENCES `leads`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`offline_conversion_id`) REFERENCES `offline_conversion_queue`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`acknowledged_by_user_id`) REFERENCES `user`(`id`) ON UPDATE no action ON DELETE set null
);
--> statement-breakpoint
CREATE UNIQUE INDEX `agency_alerts_open_dedupe_idx` ON `agency_alerts` (`organization_id`,`dedupe_key`) WHERE "agency_alerts"."resolved_at" IS NULL;--> statement-breakpoint
CREATE INDEX `agency_alerts_org_created_idx` ON `agency_alerts` (`organization_id`,`created_at`);--> statement-breakpoint
CREATE TABLE `audit_logs` (
	`id` text PRIMARY KEY NOT NULL,
	`organization_id` text NOT NULL,
	`actor_user_id` text,
	`action` text NOT NULL,
	`entity_type` text NOT NULL,
	`entity_id` text NOT NULL,
	`changes` text,
	`created_at` text DEFAULT (current_timestamp) NOT NULL,
	FOREIGN KEY (`organization_id`) REFERENCES `organization`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`actor_user_id`) REFERENCES `user`(`id`) ON UPDATE no action ON DELETE set null
);
--> statement-breakpoint
CREATE INDEX `audit_logs_org_created_idx` ON `audit_logs` (`organization_id`,`created_at`);--> statement-breakpoint
CREATE INDEX `audit_logs_entity_idx` ON `audit_logs` (`entity_type`,`entity_id`);--> statement-breakpoint
CREATE TABLE `campaign_daily_metrics` (
	`id` text PRIMARY KEY NOT NULL,
	`organization_id` text NOT NULL,
	`campaign_id` text NOT NULL,
	`date` text NOT NULL,
	`device` text NOT NULL,
	`cost_micros` integer DEFAULT 0 NOT NULL,
	`impressions` integer DEFAULT 0 NOT NULL,
	`clicks` integer DEFAULT 0 NOT NULL,
	`google_conversions` real DEFAULT 0 NOT NULL,
	`google_conversion_value_micros` integer DEFAULT 0 NOT NULL,
	`synced_at` text NOT NULL,
	FOREIGN KEY (`organization_id`) REFERENCES `organization`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`campaign_id`) REFERENCES `campaigns`(`id`) ON UPDATE no action ON DELETE cascade
);
--> statement-breakpoint
CREATE UNIQUE INDEX `campaign_daily_metrics_campaign_date_device_idx` ON `campaign_daily_metrics` (`campaign_id`,`date`,`device`);--> statement-breakpoint
CREATE INDEX `campaign_daily_metrics_org_date_idx` ON `campaign_daily_metrics` (`organization_id`,`date`);--> statement-breakpoint
CREATE TABLE `campaigns` (
	`id` text PRIMARY KEY NOT NULL,
	`organization_id` text NOT NULL,
	`client_account_id` text NOT NULL,
	`google_campaign_id` text NOT NULL,
	`name` text NOT NULL,
	`status` text NOT NULL,
	`channel_type` text,
	`created_at` text DEFAULT (current_timestamp) NOT NULL,
	`updated_at` text DEFAULT (current_timestamp) NOT NULL,
	FOREIGN KEY (`organization_id`) REFERENCES `organization`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`client_account_id`) REFERENCES `google_ads_client_accounts`(`id`) ON UPDATE no action ON DELETE cascade
);
--> statement-breakpoint
CREATE UNIQUE INDEX `campaigns_account_google_idx` ON `campaigns` (`client_account_id`,`google_campaign_id`);--> statement-breakpoint
CREATE INDEX `campaigns_org_idx` ON `campaigns` (`organization_id`);--> statement-breakpoint
CREATE TABLE `conversion_actions` (
	`id` text PRIMARY KEY NOT NULL,
	`organization_id` text NOT NULL,
	`client_account_id` text NOT NULL,
	`google_conversion_action_id` text NOT NULL,
	`name` text NOT NULL,
	`type` text NOT NULL,
	`status` text NOT NULL,
	`synced_at` text NOT NULL,
	FOREIGN KEY (`organization_id`) REFERENCES `organization`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`client_account_id`) REFERENCES `google_ads_client_accounts`(`id`) ON UPDATE no action ON DELETE cascade
);
--> statement-breakpoint
CREATE UNIQUE INDEX `conversion_actions_account_google_idx` ON `conversion_actions` (`client_account_id`,`google_conversion_action_id`);--> statement-breakpoint
CREATE TABLE `conversion_mappings` (
	`id` text PRIMARY KEY NOT NULL,
	`organization_id` text NOT NULL,
	`client_account_id` text NOT NULL,
	`trigger` text NOT NULL,
	`conversion_action_id` text NOT NULL,
	`enabled` integer DEFAULT true NOT NULL,
	`value_strategy` text DEFAULT 'none' NOT NULL,
	`fixed_value_micros` integer,
	`currency_code` text NOT NULL,
	`updated_at` text DEFAULT (current_timestamp) NOT NULL,
	FOREIGN KEY (`organization_id`) REFERENCES `organization`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`client_account_id`) REFERENCES `google_ads_client_accounts`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`conversion_action_id`) REFERENCES `conversion_actions`(`id`) ON UPDATE no action ON DELETE cascade
);
--> statement-breakpoint
CREATE UNIQUE INDEX `conversion_mappings_account_trigger_idx` ON `conversion_mappings` (`client_account_id`,`trigger`);--> statement-breakpoint
CREATE TABLE `crm_member_roles` (
	`organization_id` text NOT NULL,
	`user_id` text NOT NULL,
	`role` text NOT NULL,
	`created_at` text DEFAULT (current_timestamp) NOT NULL,
	`updated_at` text DEFAULT (current_timestamp) NOT NULL,
	PRIMARY KEY(`organization_id`, `user_id`),
	FOREIGN KEY (`organization_id`) REFERENCES `organization`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`user_id`) REFERENCES `user`(`id`) ON UPDATE no action ON DELETE cascade
);
--> statement-breakpoint
CREATE TABLE `crm_settings` (
	`organization_id` text PRIMARY KEY NOT NULL,
	`auto_upload_enabled` integer DEFAULT false NOT NULL,
	`upload_schedule` text DEFAULT 'hourly' NOT NULL,
	`auto_assignment_mode` text DEFAULT 'off' NOT NULL,
	`first_contact_sla_minutes` integer DEFAULT 60 NOT NULL,
	`reporting_currency` text DEFAULT 'USD' NOT NULL,
	`updated_at` text DEFAULT (current_timestamp) NOT NULL,
	FOREIGN KEY (`organization_id`) REFERENCES `organization`(`id`) ON UPDATE no action ON DELETE cascade
);
--> statement-breakpoint
CREATE TABLE `exchange_rates` (
	`id` text PRIMARY KEY NOT NULL,
	`base_currency` text NOT NULL,
	`quote_currency` text NOT NULL,
	`rate_date` text NOT NULL,
	`rate` real NOT NULL,
	`source` text NOT NULL,
	`fetched_at` text NOT NULL
);
--> statement-breakpoint
CREATE UNIQUE INDEX `exchange_rates_pair_date_idx` ON `exchange_rates` (`base_currency`,`quote_currency`,`rate_date`);--> statement-breakpoint
CREATE TABLE `google_ads_client_accounts` (
	`id` text PRIMARY KEY NOT NULL,
	`organization_id` text NOT NULL,
	`manager_account_id` text,
	`customer_id` text NOT NULL,
	`descriptive_name` text,
	`currency_code` text NOT NULL,
	`time_zone` text NOT NULL,
	`status` text DEFAULT 'unknown' NOT NULL,
	`last_synced_at` text,
	`created_at` text DEFAULT (current_timestamp) NOT NULL,
	`updated_at` text DEFAULT (current_timestamp) NOT NULL,
	FOREIGN KEY (`organization_id`) REFERENCES `organization`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`manager_account_id`) REFERENCES `google_ads_manager_accounts`(`id`) ON UPDATE no action ON DELETE set null
);
--> statement-breakpoint
CREATE UNIQUE INDEX `google_ads_client_accounts_org_customer_idx` ON `google_ads_client_accounts` (`organization_id`,`customer_id`);--> statement-breakpoint
CREATE INDEX `google_ads_client_accounts_manager_idx` ON `google_ads_client_accounts` (`manager_account_id`);--> statement-breakpoint
CREATE TABLE `google_ads_manager_accounts` (
	`id` text PRIMARY KEY NOT NULL,
	`organization_id` text NOT NULL,
	`oauth_connection_id` text NOT NULL,
	`customer_id` text NOT NULL,
	`descriptive_name` text,
	`currency_code` text,
	`time_zone` text,
	`status` text DEFAULT 'unknown' NOT NULL,
	`last_synced_at` text,
	`created_at` text DEFAULT (current_timestamp) NOT NULL,
	`updated_at` text DEFAULT (current_timestamp) NOT NULL,
	FOREIGN KEY (`organization_id`) REFERENCES `organization`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`oauth_connection_id`) REFERENCES `google_oauth_connections`(`id`) ON UPDATE no action ON DELETE cascade
);
--> statement-breakpoint
CREATE UNIQUE INDEX `google_ads_manager_accounts_org_customer_idx` ON `google_ads_manager_accounts` (`organization_id`,`customer_id`);--> statement-breakpoint
CREATE TABLE `google_oauth_connections` (
	`id` text PRIMARY KEY NOT NULL,
	`organization_id` text NOT NULL,
	`auth_account_id` text NOT NULL,
	`connected_by_user_id` text NOT NULL,
	`google_account_email` text,
	`revoked_at` text,
	`created_at` text DEFAULT (current_timestamp) NOT NULL,
	`updated_at` text DEFAULT (current_timestamp) NOT NULL,
	FOREIGN KEY (`organization_id`) REFERENCES `organization`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`auth_account_id`) REFERENCES `account`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`connected_by_user_id`) REFERENCES `user`(`id`) ON UPDATE no action ON DELETE cascade
);
--> statement-breakpoint
CREATE UNIQUE INDEX `google_oauth_connections_org_account_idx` ON `google_oauth_connections` (`organization_id`,`auth_account_id`);--> statement-breakpoint
CREATE TABLE `lead_assignments` (
	`id` text PRIMARY KEY NOT NULL,
	`organization_id` text NOT NULL,
	`lead_id` text NOT NULL,
	`sales_rep_id` text NOT NULL,
	`method` text NOT NULL,
	`assigned_by_user_id` text,
	`assigned_at` text NOT NULL,
	`unassigned_at` text,
	FOREIGN KEY (`organization_id`) REFERENCES `organization`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`lead_id`) REFERENCES `leads`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`sales_rep_id`) REFERENCES `sales_representatives`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`assigned_by_user_id`) REFERENCES `user`(`id`) ON UPDATE no action ON DELETE set null
);
--> statement-breakpoint
CREATE UNIQUE INDEX `lead_assignments_open_idx` ON `lead_assignments` (`lead_id`) WHERE "lead_assignments"."unassigned_at" IS NULL;--> statement-breakpoint
CREATE INDEX `lead_assignments_rep_idx` ON `lead_assignments` (`sales_rep_id`,`assigned_at`);--> statement-breakpoint
CREATE TABLE `lead_attribution` (
	`id` text PRIMARY KEY NOT NULL,
	`organization_id` text NOT NULL,
	`lead_id` text NOT NULL,
	`is_credited` integer DEFAULT false NOT NULL,
	`client_account_id` text,
	`campaign_id` text,
	`ad_group_id` text,
	`ad_id` text,
	`google_customer_id` text,
	`google_campaign_id` text,
	`google_ad_group_id` text,
	`google_ad_id` text,
	`keyword` text,
	`match_type` text,
	`search_term` text,
	`gclid` text,
	`gbraid` text,
	`wbraid` text,
	`device` text,
	`location` text,
	`landing_page_url` text,
	`utm_source` text,
	`utm_medium` text,
	`utm_campaign` text,
	`clicked_at` text,
	`created_at` text DEFAULT (current_timestamp) NOT NULL,
	FOREIGN KEY (`organization_id`) REFERENCES `organization`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`lead_id`) REFERENCES `leads`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`client_account_id`) REFERENCES `google_ads_client_accounts`(`id`) ON UPDATE no action ON DELETE set null,
	FOREIGN KEY (`campaign_id`) REFERENCES `campaigns`(`id`) ON UPDATE no action ON DELETE set null,
	FOREIGN KEY (`ad_group_id`) REFERENCES `ad_groups`(`id`) ON UPDATE no action ON DELETE set null,
	FOREIGN KEY (`ad_id`) REFERENCES `ads`(`id`) ON UPDATE no action ON DELETE set null
);
--> statement-breakpoint
CREATE UNIQUE INDEX `lead_attribution_credited_idx` ON `lead_attribution` (`lead_id`) WHERE "lead_attribution"."is_credited" = 1;--> statement-breakpoint
CREATE INDEX `lead_attribution_lead_idx` ON `lead_attribution` (`lead_id`);--> statement-breakpoint
CREATE INDEX `lead_attribution_campaign_idx` ON `lead_attribution` (`campaign_id`);--> statement-breakpoint
CREATE INDEX `lead_attribution_gclid_idx` ON `lead_attribution` (`gclid`);--> statement-breakpoint
CREATE TABLE `lead_followups` (
	`id` text PRIMARY KEY NOT NULL,
	`organization_id` text NOT NULL,
	`lead_id` text NOT NULL,
	`sales_rep_id` text,
	`type` text NOT NULL,
	`due_at` text,
	`completed_at` text,
	`outcome` text,
	`notes` text,
	`created_by_user_id` text,
	`created_at` text DEFAULT (current_timestamp) NOT NULL,
	FOREIGN KEY (`organization_id`) REFERENCES `organization`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`lead_id`) REFERENCES `leads`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`sales_rep_id`) REFERENCES `sales_representatives`(`id`) ON UPDATE no action ON DELETE set null,
	FOREIGN KEY (`created_by_user_id`) REFERENCES `user`(`id`) ON UPDATE no action ON DELETE set null
);
--> statement-breakpoint
CREATE INDEX `lead_followups_lead_idx` ON `lead_followups` (`lead_id`,`created_at`);--> statement-breakpoint
CREATE INDEX `lead_followups_org_due_idx` ON `lead_followups` (`organization_id`,`completed_at`,`due_at`);--> statement-breakpoint
CREATE INDEX `lead_followups_rep_idx` ON `lead_followups` (`sales_rep_id`,`due_at`);--> statement-breakpoint
CREATE TABLE `lead_notes` (
	`id` text PRIMARY KEY NOT NULL,
	`organization_id` text NOT NULL,
	`lead_id` text NOT NULL,
	`author_user_id` text,
	`body` text NOT NULL,
	`created_at` text DEFAULT (current_timestamp) NOT NULL,
	FOREIGN KEY (`organization_id`) REFERENCES `organization`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`lead_id`) REFERENCES `leads`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`author_user_id`) REFERENCES `user`(`id`) ON UPDATE no action ON DELETE set null
);
--> statement-breakpoint
CREATE INDEX `lead_notes_lead_idx` ON `lead_notes` (`lead_id`,`created_at`);--> statement-breakpoint
CREATE TABLE `lead_score_factors` (
	`lead_score_id` text NOT NULL,
	`factor` text NOT NULL,
	`points` integer NOT NULL,
	PRIMARY KEY(`lead_score_id`, `factor`),
	FOREIGN KEY (`lead_score_id`) REFERENCES `lead_scores`(`id`) ON UPDATE no action ON DELETE cascade
);
--> statement-breakpoint
CREATE TABLE `lead_scores` (
	`id` text PRIMARY KEY NOT NULL,
	`organization_id` text NOT NULL,
	`lead_id` text NOT NULL,
	`score` integer NOT NULL,
	`band` text NOT NULL,
	`is_current` integer DEFAULT true NOT NULL,
	`computed_at` text NOT NULL,
	FOREIGN KEY (`organization_id`) REFERENCES `organization`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`lead_id`) REFERENCES `leads`(`id`) ON UPDATE no action ON DELETE cascade
);
--> statement-breakpoint
CREATE UNIQUE INDEX `lead_scores_current_idx` ON `lead_scores` (`lead_id`) WHERE "lead_scores"."is_current" = 1;--> statement-breakpoint
CREATE INDEX `lead_scores_lead_idx` ON `lead_scores` (`lead_id`,`computed_at`);--> statement-breakpoint
CREATE INDEX `lead_scores_org_band_idx` ON `lead_scores` (`organization_id`,`is_current`,`band`);--> statement-breakpoint
CREATE TABLE `lead_scoring_weights` (
	`organization_id` text NOT NULL,
	`factor` text NOT NULL,
	`points` integer NOT NULL,
	`updated_by_user_id` text,
	`updated_at` text DEFAULT (current_timestamp) NOT NULL,
	PRIMARY KEY(`organization_id`, `factor`),
	FOREIGN KEY (`organization_id`) REFERENCES `organization`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`updated_by_user_id`) REFERENCES `user`(`id`) ON UPDATE no action ON DELETE set null
);
--> statement-breakpoint
CREATE TABLE `lead_status_history` (
	`id` text PRIMARY KEY NOT NULL,
	`organization_id` text NOT NULL,
	`lead_id` text NOT NULL,
	`from_status` text,
	`to_status` text NOT NULL,
	`changed_by_user_id` text,
	`changed_at` text NOT NULL,
	FOREIGN KEY (`organization_id`) REFERENCES `organization`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`lead_id`) REFERENCES `leads`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`changed_by_user_id`) REFERENCES `user`(`id`) ON UPDATE no action ON DELETE set null
);
--> statement-breakpoint
CREATE INDEX `lead_status_history_lead_idx` ON `lead_status_history` (`lead_id`,`changed_at`);--> statement-breakpoint
CREATE INDEX `lead_status_history_org_to_idx` ON `lead_status_history` (`organization_id`,`to_status`,`changed_at`);--> statement-breakpoint
CREATE TABLE `leads` (
	`id` text PRIMARY KEY NOT NULL,
	`organization_id` text NOT NULL,
	`client_account_id` text,
	`source_ref` text NOT NULL,
	`full_name` text,
	`email` text,
	`phone` text,
	`status` text DEFAULT 'new' NOT NULL,
	`service_match` integer,
	`budget_qualified` integer,
	`ad_user_data_consent` text DEFAULT 'unspecified' NOT NULL,
	`first_contacted_at` text,
	`last_contacted_at` text,
	`created_at` text DEFAULT (current_timestamp) NOT NULL,
	`updated_at` text DEFAULT (current_timestamp) NOT NULL,
	FOREIGN KEY (`organization_id`) REFERENCES `organization`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`client_account_id`) REFERENCES `google_ads_client_accounts`(`id`) ON UPDATE no action ON DELETE set null
);
--> statement-breakpoint
CREATE UNIQUE INDEX `leads_org_source_ref_idx` ON `leads` (`organization_id`,`source_ref`);--> statement-breakpoint
CREATE INDEX `leads_org_created_idx` ON `leads` (`organization_id`,`created_at`);--> statement-breakpoint
CREATE INDEX `leads_org_status_idx` ON `leads` (`organization_id`,`status`);--> statement-breakpoint
CREATE INDEX `leads_client_account_idx` ON `leads` (`client_account_id`);--> statement-breakpoint
CREATE TABLE `notification_preferences` (
	`organization_id` text NOT NULL,
	`user_id` text NOT NULL,
	`event` text NOT NULL,
	`in_app` integer DEFAULT true NOT NULL,
	`email` integer DEFAULT false NOT NULL,
	`updated_at` text DEFAULT (current_timestamp) NOT NULL,
	PRIMARY KEY(`organization_id`, `user_id`, `event`),
	FOREIGN KEY (`organization_id`) REFERENCES `organization`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`user_id`) REFERENCES `user`(`id`) ON UPDATE no action ON DELETE cascade
);
--> statement-breakpoint
CREATE TABLE `notifications` (
	`id` text PRIMARY KEY NOT NULL,
	`organization_id` text NOT NULL,
	`user_id` text NOT NULL,
	`event` text NOT NULL,
	`title` text NOT NULL,
	`lead_id` text,
	`alert_id` text,
	`read_at` text,
	`emailed_at` text,
	`created_at` text DEFAULT (current_timestamp) NOT NULL,
	FOREIGN KEY (`organization_id`) REFERENCES `organization`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`user_id`) REFERENCES `user`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`lead_id`) REFERENCES `leads`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`alert_id`) REFERENCES `agency_alerts`(`id`) ON UPDATE no action ON DELETE cascade
);
--> statement-breakpoint
CREATE INDEX `notifications_user_idx` ON `notifications` (`user_id`,`read_at`,`created_at`);--> statement-breakpoint
CREATE TABLE `offline_conversion_queue` (
	`id` text PRIMARY KEY NOT NULL,
	`organization_id` text NOT NULL,
	`lead_id` text NOT NULL,
	`client_account_id` text NOT NULL,
	`conversion_action_id` text NOT NULL,
	`status_history_id` text,
	`trigger` text NOT NULL,
	`order_id` text NOT NULL,
	`gclid` text,
	`gbraid` text,
	`wbraid` text,
	`hashed_email` text,
	`hashed_phone` text,
	`ad_user_data_consent` text NOT NULL,
	`conversion_at` text NOT NULL,
	`value_micros` integer,
	`currency_code` text NOT NULL,
	`status` text DEFAULT 'pending' NOT NULL,
	`attempt_count` integer DEFAULT 0 NOT NULL,
	`next_attempt_at` text,
	`lease_expires_at` text,
	`last_error_code` text,
	`last_error_message` text,
	`uploaded_at` text,
	`created_at` text DEFAULT (current_timestamp) NOT NULL,
	`updated_at` text DEFAULT (current_timestamp) NOT NULL,
	FOREIGN KEY (`organization_id`) REFERENCES `organization`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`lead_id`) REFERENCES `leads`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`client_account_id`) REFERENCES `google_ads_client_accounts`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`conversion_action_id`) REFERENCES `conversion_actions`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`status_history_id`) REFERENCES `lead_status_history`(`id`) ON UPDATE no action ON DELETE set null
);
--> statement-breakpoint
CREATE UNIQUE INDEX `offline_conversion_queue_action_order_idx` ON `offline_conversion_queue` (`conversion_action_id`,`order_id`);--> statement-breakpoint
CREATE INDEX `offline_conversion_queue_due_idx` ON `offline_conversion_queue` (`status`,`next_attempt_at`);--> statement-breakpoint
CREATE INDEX `offline_conversion_queue_org_status_idx` ON `offline_conversion_queue` (`organization_id`,`status`);--> statement-breakpoint
CREATE INDEX `offline_conversion_queue_lead_idx` ON `offline_conversion_queue` (`lead_id`);--> statement-breakpoint
CREATE TABLE `offline_conversion_upload_logs` (
	`id` text PRIMARY KEY NOT NULL,
	`organization_id` text NOT NULL,
	`queue_id` text NOT NULL,
	`attempt_number` integer NOT NULL,
	`outcome` text NOT NULL,
	`google_job_id` text,
	`http_status` integer,
	`error_code` text,
	`error_message` text,
	`triggered_by_user_id` text,
	`created_at` text DEFAULT (current_timestamp) NOT NULL,
	FOREIGN KEY (`organization_id`) REFERENCES `organization`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`queue_id`) REFERENCES `offline_conversion_queue`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`triggered_by_user_id`) REFERENCES `user`(`id`) ON UPDATE no action ON DELETE set null
);
--> statement-breakpoint
CREATE UNIQUE INDEX `offline_conversion_upload_logs_attempt_idx` ON `offline_conversion_upload_logs` (`queue_id`,`attempt_number`);--> statement-breakpoint
CREATE INDEX `offline_conversion_upload_logs_org_created_idx` ON `offline_conversion_upload_logs` (`organization_id`,`created_at`);--> statement-breakpoint
CREATE TABLE `sales_opportunities` (
	`id` text PRIMARY KEY NOT NULL,
	`organization_id` text NOT NULL,
	`lead_id` text NOT NULL,
	`sales_rep_id` text,
	`stage` text DEFAULT 'open' NOT NULL,
	`deal_value_micros` integer,
	`currency_code` text NOT NULL,
	`opened_at` text NOT NULL,
	`closed_at` text,
	`updated_at` text DEFAULT (current_timestamp) NOT NULL,
	FOREIGN KEY (`organization_id`) REFERENCES `organization`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`lead_id`) REFERENCES `leads`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`sales_rep_id`) REFERENCES `sales_representatives`(`id`) ON UPDATE no action ON DELETE set null
);
--> statement-breakpoint
CREATE INDEX `sales_opportunities_lead_idx` ON `sales_opportunities` (`lead_id`);--> statement-breakpoint
CREATE INDEX `sales_opportunities_org_stage_idx` ON `sales_opportunities` (`organization_id`,`stage`);--> statement-breakpoint
CREATE TABLE `sales_rep_client_accounts` (
	`sales_rep_id` text NOT NULL,
	`client_account_id` text NOT NULL,
	`organization_id` text NOT NULL,
	PRIMARY KEY(`sales_rep_id`, `client_account_id`),
	FOREIGN KEY (`sales_rep_id`) REFERENCES `sales_representatives`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`client_account_id`) REFERENCES `google_ads_client_accounts`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`organization_id`) REFERENCES `organization`(`id`) ON UPDATE no action ON DELETE cascade
);
--> statement-breakpoint
CREATE INDEX `sales_rep_client_accounts_account_idx` ON `sales_rep_client_accounts` (`client_account_id`);--> statement-breakpoint
CREATE TABLE `sales_representatives` (
	`id` text PRIMARY KEY NOT NULL,
	`organization_id` text NOT NULL,
	`user_id` text,
	`team_id` text,
	`display_name` text NOT NULL,
	`email` text,
	`is_active` integer DEFAULT true NOT NULL,
	`last_auto_assigned_at` text,
	`created_at` text DEFAULT (current_timestamp) NOT NULL,
	`updated_at` text DEFAULT (current_timestamp) NOT NULL,
	FOREIGN KEY (`organization_id`) REFERENCES `organization`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`user_id`) REFERENCES `user`(`id`) ON UPDATE no action ON DELETE set null,
	FOREIGN KEY (`team_id`) REFERENCES `sales_teams`(`id`) ON UPDATE no action ON DELETE set null
);
--> statement-breakpoint
CREATE UNIQUE INDEX `sales_representatives_org_user_idx` ON `sales_representatives` (`organization_id`,`user_id`);--> statement-breakpoint
CREATE INDEX `sales_representatives_team_idx` ON `sales_representatives` (`team_id`);--> statement-breakpoint
CREATE TABLE `sales_revenue` (
	`id` text PRIMARY KEY NOT NULL,
	`organization_id` text NOT NULL,
	`lead_id` text NOT NULL,
	`opportunity_id` text,
	`sales_rep_id` text,
	`amount_micros` integer NOT NULL,
	`currency_code` text NOT NULL,
	`recognized_at` text NOT NULL,
	`source` text NOT NULL,
	`external_ref` text,
	`created_by_user_id` text,
	`created_at` text DEFAULT (current_timestamp) NOT NULL,
	FOREIGN KEY (`organization_id`) REFERENCES `organization`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`lead_id`) REFERENCES `leads`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`opportunity_id`) REFERENCES `sales_opportunities`(`id`) ON UPDATE no action ON DELETE set null,
	FOREIGN KEY (`sales_rep_id`) REFERENCES `sales_representatives`(`id`) ON UPDATE no action ON DELETE set null,
	FOREIGN KEY (`created_by_user_id`) REFERENCES `user`(`id`) ON UPDATE no action ON DELETE set null
);
--> statement-breakpoint
CREATE UNIQUE INDEX `sales_revenue_org_external_idx` ON `sales_revenue` (`organization_id`,`external_ref`);--> statement-breakpoint
CREATE INDEX `sales_revenue_lead_idx` ON `sales_revenue` (`lead_id`);--> statement-breakpoint
CREATE INDEX `sales_revenue_org_recognized_idx` ON `sales_revenue` (`organization_id`,`recognized_at`);--> statement-breakpoint
CREATE TABLE `sales_teams` (
	`id` text PRIMARY KEY NOT NULL,
	`organization_id` text NOT NULL,
	`name` text NOT NULL,
	`created_at` text DEFAULT (current_timestamp) NOT NULL,
	FOREIGN KEY (`organization_id`) REFERENCES `organization`(`id`) ON UPDATE no action ON DELETE cascade
);
--> statement-breakpoint
CREATE UNIQUE INDEX `sales_teams_org_name_idx` ON `sales_teams` (`organization_id`,`name`);--> statement-breakpoint
CREATE TABLE `tracking_health` (
	`id` text PRIMARY KEY NOT NULL,
	`organization_id` text NOT NULL,
	`client_account_id` text NOT NULL,
	`check_type` text NOT NULL,
	`status` text NOT NULL,
	`metric_value` real,
	`detail` text,
	`checked_at` text NOT NULL,
	FOREIGN KEY (`organization_id`) REFERENCES `organization`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`client_account_id`) REFERENCES `google_ads_client_accounts`(`id`) ON UPDATE no action ON DELETE cascade
);
--> statement-breakpoint
CREATE INDEX `tracking_health_account_check_idx` ON `tracking_health` (`client_account_id`,`check_type`,`checked_at`);