{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"]
) }}

select
    {{ dbt_utils.surrogate_key(['onboarding_flow_id', 'previous_id', 'next_id', 'next_status_timestamp']) }} as unique_key,
    onboarding_flow_id,
    previous_status,
    previous_id,
    previous_status_timestamp,
    next_status,
    next_id,
    next_status_timestamp,
    actioner_user_id,
    actioner_email,
    duration_in_minutes,
    duration_in_hours,
    event_name,
    hrx_actionable_event_name,
    is_most_recent_event_type,
    profile_events_category,
    onboarding_checklist_category
from
    {{ ref('base_eor_employee_onboarding_logs') }}
