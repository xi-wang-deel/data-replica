{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "jira",
    tags = ["jira"],
    persist_docs={"relation": true, "columns": true}
) }}

select

    -- IDs
    js.issue_id,

    -- Strings
    js.sla_name,

    -- Numerics
    js.sla_goal_duration_hs,
    js.sla_remaining_time_hs,
    js.elapsed_time_business_hs_open,
    js.elapsed_time_calendar_hs_open,

    -- Booleans
    js.is_sla_breached,
    js.is_sla_paused,

    -- Dates

    -- Timestamps
    js.sla_start_time,
    js.sla_stop_time,
    js.sla_breached_at,
    js.first_status_update_after_breach_at,
    js.first_comment_after_breach_at

    -- Semi-structured data


from
    {{ ref('int_jira_deel__slas') }} as js
