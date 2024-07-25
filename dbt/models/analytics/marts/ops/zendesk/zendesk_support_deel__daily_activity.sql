-- zendesk_support_deel__daily_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'zendesk_support',
    tags = ['daily']
) }}

with agent_ticket_activity as (--to be removed with new tickets int daily table
    select
        *,
        sum(requester_wait_time_breach_count_by_agent)
            over (
                partition by ticket_id order by d_date
                rows between unbounded preceding and current row
            ) as rolling_requester_wait_time_breach_count,
        case
            when times_assigned_to_agent > 0
                then dense_rank() over (partition by ticket_id, agent_user_id order by d_date)
        end as agent_rank,
        sum(times_assigned_to_agent)
            over (
                partition by ticket_id order by d_date
                rows between unbounded preceding and current row
            ) as total_assignee_changes_to_date,
        sum(times_handled_by_agent)
            over (
                partition by ticket_id order by d_date
                rows between unbounded preceding and current row
            ) as total_handlings_to_date
    from {{ ref('int_zendesk_support_deel__agent_tickets_daily_activity') }}
    where d_date between '2023-06-14' and dateadd(day, -1, current_date())
),

ticket_daily_metrics as ( -- retrieves all ticket day level metrics
    select
        ticket_day_key,
        ticket_id,
        eod_assigned_agent_id,
        d_date,
        d_day_number,
        days_since_created,
        days_since_first_escalated,
        days_since_first_tagged_no_activity_for_3_days,
        is_ticket_created,
        eod_status,
        eod_group_name,
        eod_group_category,
        eod_assigned_agent_name,
        max(rolling_requester_wait_time_breach_count) as rolling_requester_wait_time_breach_count,
        sum(case when agent_rank = 1 then 1 end) as new_agent_flag,
        max(total_assignee_changes_to_date) as total_assignee_changes_to_date,
        max(total_handlings_to_date) as total_handlings_to_date,
        boolor_agg(first_reply_breach_count_by_agent > 0) as is_frt_breached,
        boolor_agg(next_reply_breach_count_by_agent > 0) as is_nrt_breached

    from
        agent_ticket_activity

    group by all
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
        days_since_first_escalated,
        days_since_first_tagged_no_activity_for_3_days,
        total_assignee_changes_to_date,
        total_handlings_to_date,
        sum(new_agent_flag)
            over (
                partition by ticket_id order by d_date rows between unbounded preceding and current row
            ) as total_distinct_assignees_to_date,


        -- Booleans
        iff(rolling_requester_wait_time_breach_count > 0, true, false) as is_tpt_sla_breached,
        is_ticket_created as is_created,
        iff(
            status not in ('closed', 'solved', 'deleted')
            and lag(status) over (partition by ticket_id order by d_date asc) in ('closed', 'solved', 'deleted'),
            true, false
        ) as is_reopened,
        iff(eod_status not in ('closed', 'solved', 'deleted'), true, false) as is_backlog,
        iff(eod_status in ('closed', 'solved', 'deleted'), true, false) as is_solved,
        is_frt_breached,
        is_nrt_breached,


        -- Dates
        d_date


        -- Timestamps


        -- Semi-structured data


    from
        ticket_daily_metrics
)

select *
from final
