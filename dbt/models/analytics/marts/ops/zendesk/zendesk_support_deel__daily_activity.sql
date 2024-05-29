-- zendesk_support_deel__daily_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'zendesk_support',
    tags = ['daily']
) }}

with final as (
    select

        -- Primary key
        key,

        -- IDs
        ticket_id,
        assigned_agent_id,

        -- Strings
        status,
        group_assigned,
        group_assigned_category,
        assigned_agent,

        -- Numerics
        d_day_number,
        days_since_created,


        -- Booleans
        is_tpt_sla_breached,
        is_created,
        is_reopened,
        is_backlog,
        is_solved,


        -- Dates
        d_date


        -- Timestamps


        -- Semi-structured data


    from
        {{ ref('int_zendesk_support_deel__daily_activity') }}
)

select *
from final
