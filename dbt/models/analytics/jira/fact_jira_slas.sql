{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "jira",
    tags = ["jira"]
) }}

select
    issue_id,
    sla_name,
    sla_start_time,
    sla_stop_time,
    is_sla_breached,
    sla_goal_duration_hs,
    sla_remaining_time_hs,
    elapsed_time_business_hs_open,
    elapsed_time_calendar_hs_open
from {{ ref('jira_slas') }}