-- fact_jira__daily_activity

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'jira',
    tags = ['daily'],
) }}

with agent_issue_activity as (
    select
        *,
        lag(eod_status_category) over (partition by issue_id order by d_date asc) as previous_eod_status_category,
        sum(processing_time_breach_count_by_agent)
            over (
                partition by issue_id order by d_date
                rows between unbounded preceding and current row
            ) as rolling_processing_time_breach_count
    from {{ ref('int_jira_deel__agent_issues_daily_activity') }}
    where d_date between '2023-06-14' and dateadd(day, -1, current_date())
),

jira_users as (
    select *
    from {{ ref('stg_jira_deel__user') }}
),

issue_day_metrics as (
    select
        issue_day_key,
        issue_id,
        eod_assigned_agent_id,
        d_date,
        d_day_number,
        days_since_created,
        is_issue_created,
        eod_status,
        eod_status_category,
        eod_assigned_team_name,
        eod_ops_sd_subcategory,
        eod_assigned_agent_name,
        linked_oshd_what_is_lacking_escalation_reasons,
        max(rolling_processing_time_breach_count) as rolling_processing_time_breach_count,
        boolor_agg(first_reply_breach_count_by_agent > 0) as is_frt_breached,
        boolor_agg(reply_breach_count_by_agent > 0) as is_reply_time_breached,
        boolor_agg(is_first_escalated_by_agent) as was_escalated

    from
        agent_issue_activity

    group by all
),

final as (
    select

        -- Primary key
        issues.issue_day_key as key,

        -- IDs
        issues.issue_id,
        issues.eod_assigned_agent_id as assignee_id,

        -- Strings
        issues.eod_status as status,
        issues.eod_status_category as status_category,
        issues.eod_assigned_team_name as team_assigned,
        issues.eod_ops_sd_subcategory as ops_sd_subcategory,
        issues.eod_assigned_agent_name as assignee,
        issues.linked_oshd_what_is_lacking_escalation_reasons as linked_oshd_what_is_lacking_escalation_reasons,
        assigned_user.email as assignee_email,

        -- Numerics
        issues.d_day_number,
        issues.days_since_created,


        -- Booleans
        iff(issues.rolling_processing_time_breach_count > 0, true, false) as is_tpt_sla_breached,
        issues.is_frt_breached,
        issues.is_reply_time_breached,
        issues.is_issue_created as is_created,
        iff(
            issues.eod_status_category != 'Done'
            and lag(issues.eod_status_category) over (partition by issues.issue_id order by issues.d_date asc) = 'Done',
            true, false
        ) as is_reopened,
        iff(issues.eod_status_category != 'Done', true, false) as is_backlog,
        iff(issues.eod_status_category = 'Done', true, false) as is_solved,
        issues.was_escalated,

        -- Dates
        issues.d_date


        -- Timestamps


        -- Semi-structured data


    from
        issue_day_metrics as issues

        left join jira_users as assigned_user
            on issues.eod_assigned_agent_id = assigned_user.id
)

select *
from final
