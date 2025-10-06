-- zendesk_support_deel__daily_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'zendesk',
    tags = ['zendesk_support']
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
    where d_date between '2023-06-14' and current_date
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
        is_ticket_created,
        eod_status,
        eod_group_name,
        eod_group_id,
        eod_group_category,
        eod_group_subcategory,
        eod_assigned_agent_name,
        max(business_days_since_frt_first_breached_and_still_unreplied) as business_days_since_frt_first_breached_and_still_unreplied,
        max(business_days_since_nrt_first_breached_and_still_unreplied) as business_days_since_nrt_first_breached_and_still_unreplied,
        max(business_days_since_tpt_first_breached_and_still_unsolved) as business_days_since_tpt_first_breached_and_still_unsolved,
        max(rolling_requester_wait_time_breach_count) as rolling_requester_wait_time_breach_count,
        sum(case when agent_rank = 1 then 1 end) as new_agent_flag,
        max(total_assignee_changes_to_date) as total_assignee_changes_to_date,
        sum(times_assigned_to_agent) as assignee_changes,
        sum(times_handled_by_agent) as handlings,
        count(distinct iff(times_assigned_to_agent > 0, agent_user_id, null)) as distinct_assignees,
        max(total_handlings_to_date) as total_handlings_to_date,
        sum(escalations_to_zd_by_agent) as escalations_to_zd,
        sum(escalations_to_jira_by_agent) as escalations_to_jira,
        sum(incorrect_escalations_to_zd_by_agent) as incorrect_escalations_to_zd,
        sum(incorrect_escalations_to_jira_by_agent) as incorrect_escalations_to_jira,
        boolor_agg(first_reply_breach_count_by_agent > 0) as is_frt_breached,
        boolor_agg(next_reply_breach_count_by_agent > 0) as is_nrt_breached,
        boolor_agg(requester_wait_time_breach_count_by_agent > 0) as is_tpt_breached,
        boolor_agg(resolution_time_breach_count_by_agent > 0) as is_trt_breached,
        boolor_agg(first_reply_breach_unfulfilled_eod_count_by_agent > 0) as is_frt_breached_eod,
        boolor_agg(next_reply_breach_unfulfilled_eod_count_by_agent > 0) as is_nrt_breached_eod,
        boolor_agg(requester_wait_time_breach_unfulfilled_eod_count_by_agent > 0) as is_tpt_breached_eod,
        boolor_agg(resolution_time_breach_unfulfilled_eod_count_by_agent > 0) as is_trt_breached_eod,
        boolor_agg(was_first_escalated_by_agent = true) as is_first_escalated,
        max(ticket_times_reopened) as times_reopened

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
        eod_group_id as assigned_group_id,

        -- Strings
        eod_status as status,
        eod_group_name as group_assigned,
        eod_group_category as group_assigned_category,
        eod_group_subcategory as group_assigned_subcategory,
        eod_assigned_agent_name as assigned_agent,

        -- Numerics
        d_day_number,
        days_since_created,
        days_since_first_escalated,
        iff(is_frt_breached_eod, 0, business_days_since_frt_first_breached_and_still_unreplied)
            as business_days_since_frt_first_breached_and_still_unreplied,
        iff(is_nrt_breached_eod, 0, business_days_since_nrt_first_breached_and_still_unreplied)
            as business_days_since_nrt_first_breached_and_still_unreplied,
        iff(is_tpt_breached_eod, 0, business_days_since_tpt_first_breached_and_still_unsolved)
            as business_days_since_tpt_first_breached_and_still_unsolved,
        total_assignee_changes_to_date,
        total_handlings_to_date,
        sum(new_agent_flag)
            over (
                partition by ticket_id order by d_date rows between unbounded preceding and current row
            ) as total_distinct_assignees_to_date,
        times_reopened as times_reopened_today,
        assignee_changes,
        handlings,
        distinct_assignees as distinct_assignees_on_ticket_this_day,
        escalations_to_zd,
        escalations_to_jira,
        incorrect_escalations_to_zd,
        incorrect_escalations_to_jira,


        -- Booleans
        iff(rolling_requester_wait_time_breach_count > 0, true, false) as has_tpt_sla_breach,
        is_ticket_created as is_created,
        iff(
            eod_status not in ('closed', 'solved', 'deleted')
            and lag(status) over (partition by ticket_id order by d_date asc) in ('closed', 'solved', 'deleted'),
            true, false
        ) as is_reopened_today,
        iff(eod_status not in ('closed', 'solved', 'deleted'), true, false) as is_backlog,
        iff(eod_status in ('closed', 'solved', 'deleted'), true, false) as is_closed,
        iff(
            eod_status in ('closed', 'solved', 'deleted')
            and (
                lag(status) over (partition by ticket_id order by d_date asc) not in ('closed', 'solved', 'deleted')
                or is_ticket_created -- tickets that are created and solved on the same day
            ),
            true, false
        ) as is_solved_today,
        is_frt_breached,
        is_nrt_breached,
        is_tpt_breached,
        is_trt_breached,
        iff(
            eod_group_id != lag(eod_group_id) over (partition by ticket_id order by d_date asc),
            true,
            false
        ) as has_been_transferred_from_another_group,
        iff(
            eod_group_category != lag(eod_group_category) over (partition by ticket_id order by d_date asc),
            true,
            false
        ) as has_been_transferred_from_another_group_category,
        iff(
            eod_group_id != lead(eod_group_id) over (partition by ticket_id order by d_date asc),
            true,
            false
        ) as is_transferred_to_another_group_tomorrow,
        iff(
            eod_group_category != lead(eod_group_category) over (partition by ticket_id order by d_date asc),
            true,
            false
        ) as is_transferred_to_another_group_category_tomorrow,


        -- Dates
        d_date


        -- Timestamps


        -- Semi-structured data


    from
        ticket_daily_metrics
)

select *
from final
