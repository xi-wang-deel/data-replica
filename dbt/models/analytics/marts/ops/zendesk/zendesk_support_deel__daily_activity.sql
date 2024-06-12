-- zendesk_support_deel__daily_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'zendesk_support',
    tags = ['daily']
) }}

with agent_ticket_activity as (
    select
        *,
        lag(eod_status) over (partition by ticket_id order by d_date asc) as previous_eod_status,
        sum(requester_wait_time_breach_count_by_agent)
            over (
                partition by ticket_id order by d_date
                rows between unbounded preceding and current row
            ) as rolling_requester_wait_time_breach_count
    from {{ ref('int_zendesk_support_deel__agent_tickets_daily_activity') }}
    where d_date between '2023-06-14' and dateadd(day, -1, current_date())
),

final as (
    select

        -- Primary key
        ticket_day_key as key,

        -- IDs
        ticket_id,
        try_cast(eod_assigned_agent_id as number) as assigned_agent_id,

        -- Strings
        eod_status as status,
        eod_group_name as group_assigned,
        eod_group_category as group_assigned_category,
        eod_assigned_agent_name as assigned_agent,

        -- Numerics
        d_day_number,
        days_since_created,


        -- Booleans
        iff(rolling_requester_wait_time_breach_count > 0, true, false) as is_tpt_sla_breached,
        is_ticket_created as is_created,
        iff(status not in ('closed', 'solved', 'deleted') and previous_eod_status in ('closed', 'solved', 'deleted'), true, false) as is_reopened,
        iff(status not in ('closed', 'solved', 'deleted'), true, false) as is_backlog,
        iff(status in ('closed', 'solved', 'deleted'), true, false) as is_solved,
        boolor_agg(first_reply_breach_count_by_agent > 0) as is_frt_breached,
        boolor_agg(next_reply_breach_count_by_agent > 0) as is_nrt_breached,


        -- Dates
        d_date


        -- Timestamps


        -- Semi-structured data


    from
        agent_ticket_activity

    group by all
)

select *
from final
