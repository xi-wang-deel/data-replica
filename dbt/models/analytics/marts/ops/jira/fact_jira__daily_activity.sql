-- fact_jira__daily_activity.sql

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
        assigned_user.email as assignee_email,

        -- Numerics
        issues.d_day_number,
        issues.days_since_created,


        -- Booleans
        iff(issues.rolling_processing_time_breach_count > 0, true, false) as is_tpt_sla_breached,
        boolor_agg(issues.first_reply_breach_count_by_agent > 0) as is_frt_breached,
        boolor_agg(issues.reply_breach_count_by_agent > 0) as is_reply_time_breached,
        issues.is_issue_created as is_created,
        iff(issues.eod_status_category != 'Done' and issues.previous_eod_status_category = 'Done', true, false) as is_reopened,
        iff(issues.eod_status_category != 'Done', true, false) as is_backlog,
        iff(issues.eod_status_category = 'Done', true, false) as is_solved,
        boolor_agg(issues.is_first_escalated_by_agent) as was_escalated,

        -- Dates
        issues.d_date


        -- Timestamps


        -- Semi-structured data


    from
        agent_issue_activity as issues

        left join jira_users as assigned_user
            on issues.eod_assigned_agent_id = assigned_user.id

    group by all
)

select *
from final
