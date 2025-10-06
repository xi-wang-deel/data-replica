DB_LIST = ["ANALYTICS", "TRANSFORMATION", "OUTBOUND_INTEGRATIONS"]

OBSOLETE_DBT_MODEL_EXCEPTIONS = [
    "dim_date",
    "fact_inbound_leads_attribution",
    "fact_inbound_leads",
    "fact_outbound_leads",
    "gtm_funnel_action_date",
    "heap_website_sessions",
    "hubspot_email_campaigns",
    "multi_channel_overview_country_dashboard",
    "paid_performance",
    "resource_downloads_attribution",
    "salesforce_campaigns",
    "deel_hr_demos_w_mkt_touchpoints",
    "fact_heap_sessions",
    "base_sessions",
    "events",
    "fact_heap_events",
    "growth_demos_booked",
    "growth_tools_events",
    "hris_upselling_heap_events",
    "fact_api_tracking",
    "salesforce_model",
    "dim_partnerships_manager",
    "organization_access_entitlements",
    "fact_organization_activity",
    "coralogix_unload_audit",
    "stg_snowflake_security_monitoring__access_history_archive",
    "stg_snowflake_security_monitoring__query_history_archive",
    "stg_snowflake_security_monitoring__t_users_archive",
    "stg_snowflake_security_monitoring__users_active",
    "internal_jobtitles",
    "external_salary_jobtitles",
    "attribution",
    "marketing_campaigns",
    "paid_search_keywords",
    "paid_marketing_performance"
]

OBSOLETE_SNOWFLAKE_TABLES_EXCEPTIONS = {
    # "db_name":{ "schema_name": ["table_name_1", "table_name_2"] }
    "ANALYTICS": {},
    "TRANSFORMATION": {},
    "OUTBOUND_INTEGRATIONS": {
        "CORALOGIX": ["CORALOGIX_UNLOAD_AUDIT"]
    },
}
