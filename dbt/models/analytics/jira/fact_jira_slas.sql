{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "jira",
    tags = ["jira"]
) }}

select
    js.issue_id,
    js.sla_name,
    js.sla_start_time,
    js.sla_stop_time,
    js.is_sla_breached,
    js.is_sla_paused,
    js.sla_goal_duration_hs,
    js.sla_remaining_time_hs,
    js.elapsed_time_business_hs_open,
    js.elapsed_time_calendar_hs_open,
    case
        when js.sla_name = 'Total Processing Time' then ji.tpt_breached_at::timestamp
        when js.sla_name = 'Pending Requestor SLA' then ji.pending_requestor_breached_at::timestamp
        when js.sla_name = 'L3 Processing Time' then ji.l3_breached_at::timestamp
    end as sla_breached_at
from {{ ref('jira_slas') }} as js
    left join {{ ref('int_jira_issues') }} as ji
        on js.issue_id = ji.issue_id