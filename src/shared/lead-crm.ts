// Enum values shared by the SQLite and Postgres lead-CRM schemas and the
// services that validate input against them. See
// specs/0011-lead-intelligence-crm.md for what each value means.

export const CRM_ROLES = [
  "admin",
  "ppc_manager",
  "sales_manager",
  "sales_rep",
  "viewer",
] as const;

export const GOOGLE_ADS_ACCOUNT_STATUSES = [
  "enabled",
  "paused",
  "suspended",
  "cancelled",
  "unknown",
] as const;

export const LEAD_STATUSES = [
  "new",
  "contacted",
  "responded",
  "follow_up",
  "appointment_scheduled",
  "qualified",
  "won",
  "lost",
] as const;

// Explicit consent signal forwarded to Google Ads (ConsentStatus). "unspecified"
// is not "denied": eligibility rules in the spec decide what is uploadable.
export const CONSENT_STATUSES = ["granted", "denied", "unspecified"] as const;

export const LEAD_SCORE_FACTORS = [
  "valid_email",
  "valid_phone",
  "successful_contact",
  "customer_response",
  "service_match",
  "budget_qualified",
  "appointment_booked",
  "sales_opportunity",
  "qualified_status",
  "closed_won",
] as const;

export const LEAD_SCORE_BANDS = [
  "low",
  "medium",
  "high",
  "sales_ready",
] as const;

export const ASSIGNMENT_METHODS = [
  "manual",
  "round_robin",
  "account_rule",
  "team",
  "reassignment",
] as const;

export const FOLLOWUP_TYPES = [
  "call",
  "email",
  "callback",
  "appointment",
  "task",
] as const;

export const FOLLOWUP_OUTCOMES = [
  "connected",
  "no_answer",
  "voicemail",
  "wrong_number",
  "email_sent",
  "email_replied",
  "appointment_booked",
  "not_interested",
  "completed",
] as const;

export const OPPORTUNITY_STAGES = ["open", "won", "lost"] as const;

export const REVENUE_SOURCES = ["manual", "import", "api"] as const;

// Lead statuses that can queue an offline conversion.
export const CONVERSION_TRIGGERS = [
  "qualified",
  "appointment_scheduled",
  "won",
] as const;

export const CONVERSION_VALUE_STRATEGIES = [
  "none",
  "fixed",
  "deal_value",
  "revenue",
] as const;

export const UPLOAD_SCHEDULES = ["immediate", "hourly", "daily"] as const;

export const AUTO_ASSIGNMENT_MODES = [
  "off",
  "round_robin",
  "account_rule",
] as const;

// "uploaded" is set only after Google confirms the row without a
// partial-failure error. "ineligible" never retries; "failed" retries until
// max attempts, then becomes "dead".
export const OFFLINE_CONVERSION_STATUSES = [
  "pending",
  "uploading",
  "uploaded",
  "failed",
  "dead",
  "ineligible",
  "cancelled",
] as const;

export const UPLOAD_ATTEMPT_OUTCOMES = [
  "success",
  "partial_failure",
  "retryable_error",
  "permanent_error",
] as const;

export const TRACKING_HEALTH_CHECKS = [
  "click_id_capture_rate",
  "auto_tagging",
  "conversion_action_status",
  "lead_ingest_recency",
  "upload_success_rate",
] as const;

export const HEALTH_STATUSES = ["ok", "warning", "error"] as const;

export const ALERT_TYPES = [
  "no_recent_leads",
  "rising_cpl",
  "low_lead_quality",
  "upload_failed",
  "missing_click_ids",
  "tracking_issue",
  "followup_awaiting",
  "lead_quality_shift",
] as const;

export const ALERT_SEVERITIES = ["info", "warning", "critical"] as const;

export const NOTIFICATION_EVENTS = [
  "lead_received",
  "lead_sla_breached",
  "followup_overdue",
  "appointment_scheduled",
  "lead_qualified",
  "lead_converted",
  "upload_failed",
] as const;

export const AUDIT_ENTITY_TYPES = [
  "lead",
  "lead_assignment",
  "lead_followup",
  "lead_scoring_weight",
  "sales_opportunity",
  "sales_revenue",
  "conversion_mapping",
  "offline_conversion",
  "crm_settings",
  "crm_member_role",
  "google_ads_account",
] as const;
