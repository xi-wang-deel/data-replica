--zendesk_support_deel__agents_aggregations.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with agents_aggregations as (
    select
        date_trunc('day', t.updated) as date,
        t.user_id,
        t.user_name as agent_name,
        u.support_team_lead,
        sum(case when t.new_status in ('open', 'reopened') then 1 else 0 end) as count_daily_engagement,
        sum(case when t.value in ('pending') then 1 else 0 end) as count_daily_pending,
        sum(case when t.value in ('hold') then 1 else 0 end) as count_daily_hold,
        sum(case when t.value in ('solved') then 1 else 0 end) as count_daily_solved

    from
        {{ ref('int_zendesk_support_deel__tickets_field_history') }} as t
        left join {{ ref('int_zendesk_support_deel__users') }} as u
            on t.user_id = u.user_id
    where t.user_role = 'agent'
    group by 1, 2, 3, 4
    order by 1, 2, 3, 4
)

select

    -- IDs
    user_id,

    -- Strings
    agent_name,
    support_team_lead,

    -- Numerics
    count_daily_engagement,
    count_daily_pending,
    count_daily_hold,
    count_daily_solved,

    -- Booleans


    -- Dates
    date

    -- Timestamps


    -- Semi-structured data


from
    agents_aggregations
