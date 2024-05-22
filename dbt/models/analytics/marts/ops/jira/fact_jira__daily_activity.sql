-- fact_jira__daily_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'jira',
    tags = ['daily'],
) }}

with final as (
    select

        -- Primary key
        issues.key,

        -- IDs
        issues.issue_id,
        issues.assignee_id,

        -- Strings
        issues.status,
        issues.status_category,
        issues.team_assigned,
        issues.ops_sd_subcategory,
        issues.assignee,
        issues.assignee_email,

        -- Numerics
        issues.d_day_number,
        issues.days_since_created,


        -- Booleans
        issues.is_tpt_sla_breached,
        issues.is_created,
        issues.is_reopened,
        issues.is_backlog,
        issues.is_solved,


        -- Dates
        issues.d_date


        -- Timestamps


        -- Semi-structured data


    from
        {{ ref('int_jira_deel__daily_activity') }} as issues
)

select final.*
from final
