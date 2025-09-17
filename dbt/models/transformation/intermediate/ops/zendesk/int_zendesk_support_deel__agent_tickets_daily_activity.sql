-- int_zendesk_support_deel__agent_tickets_daily_activity.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['zendesk_support']
) }}

with

/*
 Import CTEs below
 - int_zendesk_support_deel__tickets to get the current status, and created date and various features of the ticket
 - int_zendesk_support_deel__slas to get the SLA metrics on a ticket and the agent assigned at the time
 - int_zendesk_support_deel__events_history to capture the slowly changing dimensions
    eg. status, assignee, group and timestamps for solved tickets
    and handling details
 - int_zendesk_support_deel__tickets_base_conversation to get the comment count for tickets
 */

tickets_base as (
    select *
    from {{ ref('int_zendesk_support_deel__tickets') }}
),

events_history as (
    select *
    from {{ ref('int_zendesk_support_deel__events_history') }}
),

non_movement_events as (
    select
        *,
        row_number()
            over (partition by ticket_id, date_trunc('day', event_started_at) order by event_started_at desc, tickets_field_history_unique_id asc)
            as daily_activity_order_desc
    from events_history
    where is_movement_event_category = false
),

ticket_comments as (
    select *
    from {{ ref('int_zendesk_support_deel__tickets_base_conversation') }}
    where role = 'agent'
),

intryc_qa_evaluations as (
    select *
    from {{ ref('int_intryc_evaluations') }}
    -- qualify to deduplicate ZD tickets
    qualify row_number() over (partition by zendesk_ticket_id order by score asc, created_at desc) = 1
),

sla_daily_activity as (
    select *
    from {{ ref('int_zendesk_support_deel__agent_tickets_sla_daily_activity') }}
),

date_spine as (
    select *
    from {{ ref('int_date') }}
    where date <= current_date
),

tickets_status_history as ( -- calculates some window functions on a subset of the field history (status changes)
    select
        *,
        -- looks for the next "non closed" status on a ticket. If there are no "non closed" statuses in future, returns null
        lead(iff(event_starting_value_name in ('closed', 'solved', 'deleted'), null, event_starting_value_name)) ignore nulls
            over (partition by ticket_id order by event_started_at) as next_non_closed_field_value
    from
        events_history

    where event_category = 'status'
),

ticket_movement_history as (
    select
        *,
        row_number()
            over (partition by event_starting_value_raw, event_category order by event_started_at asc)
            as original_ticket_escalation_order_asc
    from
        events_history

    where
        event_category in ('escalation', 'internal_help')
        and movement_event_moved_from_tool = 'zendesk'
),

first_escalated as (
    select
        event_starting_value_raw::string as ticket_id,
        min(event_started_at) as first_escalated_at
    from
        ticket_movement_history
    group by 1
),

end_date as ( -- assigns an "end date" to a ticket.
-- Tickets are only considered closed if they do not move into a "non closed" status in the future
    select
        ticket_id,
        max(iff(event_starting_value_name = 'solved', event_started_at, null)) as max_solved_at,
        max(iff(event_starting_value_name = 'closed', event_started_at, null)) as max_closed_at,
        max(iff(event_starting_value_name = 'deleted', event_started_at, null)) as max_deleted_at,
        coalesce(max_solved_at, max_closed_at, max_deleted_at) as ticket_end_at,
        date_trunc('day', ticket_end_at) as ticket_closed_date
    from tickets_status_history
    where next_non_closed_field_value is null -- filters for status changes where the ticket does not reopen in future
    group by all
),

tickets as ( -- gets some basic information about the ticket, including the start and end date
    select
        tickets_base.ticket_id,
        -- adding no_user_attributed means when there's no agent assigned means that we still capture these actions
        coalesce(nullif(tickets_base.csat_owner_agent_id, '-1'), 'no_user_attributed') as csat_user_id,
        tickets_base.ticket_linked_organization_id,
        date_trunc('day', tickets_base.created_at) as created_date,
        date_trunc('day', first_escalated.first_escalated_at) as first_escalated_date,
        date_trunc('day', tickets_base.csat_inserted_at) as csat_inserted_date,
        date_trunc('day', tickets_base.agent_aisat_created_at) as aisat_created_date,
        created_date as custom_start_date,
        end_date.ticket_closed_date,
        coalesce(end_date.ticket_closed_date, current_date) as custom_end_date,
        tickets_base.status,
        tickets_base.zd_rc_0_business_unit as business_unit,
        tickets_base.zd_rc_0_primary_product_code as primary_product_code,
        tickets_base.zd_rc_0_product_team as custom_product_team,
        tickets_base.agent_csat_score,
        tickets_base.agent_aisat_score as agent_aisat_score,
        tickets_base.exclude_from_analytics,
        contains(tickets_base.all_tags_aggregated, 'long_process') as is_long_process
    from
        tickets_base
        left join end_date
            on tickets_base.ticket_id = end_date.ticket_id
        left join first_escalated
            on tickets_base.ticket_id = first_escalated.ticket_id
),

ticket_escalations as (
    select
        event_starting_value_raw::string as ticket_id,
        coalesce(nullif(author_user_id::string, '-1'), event_assigned_agent_id, 'no_user_attributed') as escalation_user_id,
        date_trunc('day', event_started_at) as escalation_date,
        count_if(movement_event_moved_to_tool = 'zendesk') as zendesk_escalations,
        count_if(movement_event_moved_to_tool = 'jira') as jira_escalations,
        count_if(movement_event_moved_to_tool = 'zendesk' and is_escalation_declined) as zendesk_incorrect_escalations,
        count_if(movement_event_moved_to_tool = 'jira' and is_escalation_declined) as jira_incorrect_escalations,
        boolor_agg(original_ticket_escalation_order_asc = 1) as was_first_escalated_by_agent
    from
        ticket_movement_history
    where event_category = 'escalation'
    group by all
),

internal_help_requests as (
    select
        event_starting_value_raw::string as ticket_id,
        coalesce(nullif(author_user_id::string, '-1'), event_assigned_agent_id, 'no_user_attributed') as internal_help_user_id,
        date_trunc('day', event_started_at) as internal_help_date,
        count(*) as ih_requests,
        count_if(movement_event_subcategory = 'assistance_request') as assistance_ih_requests,
        count_if(movement_event_subcategory = 'reassignment_request') as reassignment_ih_requests
    from
        ticket_movement_history
    where event_category = 'internal_help'
    group by all
),

assigned_users as (-- aggregates  ticket assignments x assignee x date
    select
        ticket_id,
        coalesce(event_assigned_agent_id, 'no_user_attributed') as assigned_user_id,
        date_trunc('day', event_started_at) as assigned_date,
        count(case when event_category = 'assign' then 1 end) as times_assigned_to_agent,
        count(case when event_category = 'handling' then 1 end) as times_handled_by_agent
    from
        events_history

    where
        event_category in ('assign', 'handling')

    group by 1, 2, 3
),

productivity_actions as (-- aggregates  productivity actions x assignee x date
    select
        ticket_id,
        coalesce(event_assigned_agent_id, 'no_user_attributed') as assigned_user_id,
        date_trunc('day', event_started_at) as productivity_date,
        count(*) as productivity_actions_by_agent
    from
        tickets_status_history

    where
        is_cx_productivity = true

    group by 1, 2, 3
),

solved_tickets as ( -- aggregates solved ticket counts and flags on a ticket x assignee x day level
    select
        ticket_id,
        -- adding no_user_attributed means when there's no agent assigned means that we still capture these actions
        coalesce(nullif(event_assigned_agent_id, '-1'), 'no_user_attributed') as assigned_user_id,
        date_trunc('day', event_started_at) as solved_date,
        boolor_agg(event_starting_value_activity_rank_asc = 1) as was_first_solved_by_agent, -- first time the ticket was solved
        boolor_agg(event_starting_value_activity_rank_desc = 1 and next_non_closed_field_value is null) as was_finally_solved_by_agent, -- last time the ticket was solved, and was not reopened
        count(event_starting_value_activity_rank_asc is not null) as times_solved_by_agent
    from
        tickets_status_history

    where
        event_starting_value_name = 'solved'

    group by all
),

reopened_tickets as ( -- aggregates reopened ticket counts and flags on a ticket x day level
    select
        ticket_id,
        date_trunc('day', event_started_at) as reopened_date,
        count(*) as times_reopened,
        count_if(cx_volume_type = 'reopened_by_end_user') as times_reopened_by_end_user
    from
        tickets_status_history

    where
        event_starting_value_name = 'reopened'

    group by all
),

ticket_comment_count as (
    select
        ticket_id,
        -- adding no_user_attributed means when there's no agent assigned means that we still capture these actions
        coalesce(nullif(user_id::string, '-1'), 'no_user_attributed') as commenter_user_id,
        date_trunc('day', created) as comment_created_date,
        count(iff(is_public = true, ticket_id, null)) as count_public_comments,
        count(iff(is_public = false, ticket_id, null)) as count_internal_comments
    from
        ticket_comments
    group by all
),

ticket_qa_scores as ( -- gets ticket QA evaluation scores for agent
    select
        zendesk_ticket_id as ticket_id,
        -- adding no_user_attributed means when there's no agent assigned means that we still capture these actions
        coalesce(reviewee_zendesk_user_id::string, 'no_user_attributed') as reviewee_zendesk_user_id,
        date_trunc('day', completed_at) as qa_completed_date,
        is_passed as is_qa_passed,
        score as qa_score

    from
        intryc_qa_evaluations
),

ticket_aisat_scores as (
    select
        t.ticket_id,
        t.agent_aisat_score,
        coalesce(nullif(t.csat_user_id::string, 'no_user_attributed'), s.assigned_user_id::string) as aisat_user_id,
        least_ignore_nulls(t.aisat_created_date, s.solved_date) as aisat_created_date
    from
        tickets as t
        left join solved_tickets as s
            on
                t.ticket_id = s.ticket_id
                and s.was_finally_solved_by_agent
    where t.agent_aisat_score is not null
),

last_daily_updates as ( -- gets the state of the ticket at the end of the day including status, group and assignee
    select
        ticket_id,
        date_trunc('day', event_started_at) as valid_from_date,
        lead(event_started_at) over (partition by ticket_id order by event_started_at asc) as valid_to,
        coalesce(dateadd(day, -1, date_trunc('day', valid_to)), current_date) as valid_to_date,
        event_status as ticket_status,
        event_assigned_group_id as assigned_group_id,
        event_assigned_group as assigned_group_name,
        event_assigned_group_category as assigned_group_category,
        event_assigned_group_subcategory as assigned_group_subcategory,
        event_assigned_agent_name as assigned_user_name,
        event_assigned_agent_id as assigned_user_id

    from
        non_movement_events
    where daily_activity_order_desc = 1 -- filters for the last activity to happen on the ticket on a day (one row per ticket per day)

),

ticket_activity_joined as ( -- creates a ticket x user x date spine for the days that an "action" happened
    select
        ticket_id,
        assigned_user_id::string as user_id,
        assigned_date as date,
        'assigned' as type
    from
        assigned_users
    union distinct
    select
        ticket_id,
        assigned_user_id::string as user_id,
        solved_date as date,
        'solved' as type
    from
        solved_tickets
    union distinct
    select
        ticket_id,
        csat_user_id::string as user_id,
        csat_inserted_date as date,
        'csat' as type
    from
        tickets -- to be migrated to int_tickets_daily
    where agent_csat_score is not null
    union distinct
    select
        ticket_id,
        aisat_user_id::string as user_id,
        aisat_created_date as date,
        'aisat' as type
    from
        ticket_aisat_scores -- to be migrated to int_tickets_daily
    where agent_aisat_score is not null
    union distinct
    select
        ticket_id,
        commenter_user_id::string as user_id,
        comment_created_date as date,
        'comment' as type
    from
        ticket_comment_count
    union distinct
    select
        ticket_id,
        reviewee_zendesk_user_id::string as user_id,
        qa_completed_date as date,
        'qa' as type
    from
        ticket_qa_scores
    union distinct
    select
        ticket_id,
        escalation_user_id::string as user_id,
        escalation_date as date,
        'escalation' as type
    from
        ticket_escalations
    union distinct
    select
        ticket_id,
        sla_agent_user_id::string as user_id,
        d_date as date,
        sla_activity_types as type
    from
        sla_daily_activity
    union distinct
    select
        ticket_id,
        assigned_user_id::string as user_id,
        productivity_date as date,
        'productivity' as type
    from
        productivity_actions
    union distinct
    select
        ticket_id,
        internal_help_user_id::string as user_id,
        internal_help_date as date,
        'internal_help' as type
    from
        internal_help_requests
),

final as (
    select

        -- Primary ID
        {{ dbt_utils.generate_surrogate_key(['date_spine.date', 't.ticket_id', 'ta.user_id']) }} as ticket_agent_day_key,

        -- IDs
        t.ticket_id,
        coalesce(ta.user_id, 'no_user_attributed') as agent_user_id, --
        daily_update.assigned_user_id as eod_assigned_agent_id,
        daily_update.assigned_group_id as eod_group_id,
        t.ticket_linked_organization_id,
        {{ dbt_utils.generate_surrogate_key(['date_spine.date', 't.ticket_id']) }} as ticket_day_key,
        {{ dbt_utils.generate_surrogate_key(['date_spine.date', 'agent_user_id']) }} as agent_day_key,

        -- Strings
        daily_update.ticket_status as eod_status,
        daily_update.assigned_user_name as eod_assigned_agent_name,
        daily_update.assigned_group_name as eod_group_name,
        daily_update.assigned_group_category as eod_group_category,
        daily_update.assigned_group_subcategory as eod_group_subcategory,
        t.business_unit,
        t.primary_product_code,
        t.custom_product_team,
        listagg(ta.type, ', ') as agent_activity_types, -- added for ease in debugging

        -- Dates
        date_spine.date as d_date,

        -- Numerics
        date_spine.day as d_day_number,
        datediff('days', t.created_date, date_spine.date) as days_since_created, -- to be migrated to int_tickets_daily
        iff(date_spine.date >= t.first_escalated_date, datediff('days', t.first_escalated_date, date_spine.date), null) as days_since_first_escalated,
        coalesce(r.times_reopened, 0) as ticket_times_reopened,
        coalesce(r.times_reopened_by_end_user, 0) as ticket_times_reopened_by_end_user,

        -- a.Metric timings
        sla_activity.total_business_seconds_used_to_fulfill_frt as total_business_seconds_used_to_fulfill_frt_by_agent,
        sla_activity.total_business_seconds_used_to_fulfill_nrt as total_business_seconds_used_to_fulfill_nrt_by_agent,
        sla_activity.total_business_seconds_used_to_fulfill_rt as total_business_seconds_used_to_fulfill_rt_by_agent,
        sla_activity.total_business_seconds_used_to_fulfill_tpt as total_business_seconds_used_to_fulfill_tpt_by_agent,
        sla_activity.total_business_seconds_used_to_fulfill_trt as total_business_seconds_used_to_fulfill_trt_by_agent,
        sla_activity.total_business_seconds_used_to_fulfill_speed_of_answer as total_business_seconds_used_to_fulfill_speed_of_answer_by_agent,

        -- b. SLA breaches and fulfillments
        coalesce(sla_activity.first_reply_time_sla_fulfilled_count_by_agent, 0) as first_reply_time_sla_fulfilled_count_by_agent,
        coalesce(sla_activity.next_reply_time_sla_fulfilled_count_by_agent, 0) as next_reply_time_sla_fulfilled_count_by_agent,
        coalesce(sla_activity.requester_wait_time_sla_fulfilled_count_by_agent, 0) as requester_wait_time_sla_fulfilled_count_by_agent,
        coalesce(sla_activity.resolution_time_sla_fulfilled_count_by_agent, 0) as resolution_time_sla_fulfilled_count_by_agent,

        coalesce(sla_activity.first_reply_time_fulfilled_instances_by_agent, 0) as first_reply_time_fulfilled_instances_by_agent,
        coalesce(sla_activity.next_reply_time_fulfilled_instances_by_agent, 0) as next_reply_time_fulfilled_instances_by_agent,
        coalesce(sla_activity.reply_time_fulfilled_instances_by_agent, 0) as reply_time_fulfilled_instances_by_agent,
        coalesce(sla_activity.requester_wait_time_fulfilled_instances_by_agent, 0) as requester_wait_time_fulfilled_instances_by_agent,
        coalesce(sla_activity.resolution_time_fulfilled_instances_by_agent, 0) as resolution_time_fulfilled_instances_by_agent,
        coalesce(sla_activity.speed_of_answer_fulfilled_instances_by_agent, 0) as speed_of_answer_fulfilled_instances_by_agent,

        coalesce(sla_activity.first_reply_breach_count_by_agent, 0) as first_reply_breach_count_by_agent,
        coalesce(sla_activity.next_reply_breach_count_by_agent, 0) as next_reply_breach_count_by_agent,
        coalesce(sla_activity.requester_wait_time_breach_count_by_agent, 0) as requester_wait_time_breach_count_by_agent,
        coalesce(sla_activity.resolution_time_breach_count_by_agent, 0) as resolution_time_breach_count_by_agent,
        coalesce(sla_activity.periodic_update_time_breach_count_by_agent, 0) as periodic_update_time_breach_count_by_agent,

        coalesce(sla_activity.first_reply_time_sla_breached_fulfillment_count_by_agent, 0)
            as first_reply_time_sla_breached_fulfillment_count_by_agent,
        coalesce(sla_activity.next_reply_time_sla_breached_fulfillment_count_by_agent, 0) as next_reply_time_sla_breached_fulfillment_count_by_agent,
        coalesce(sla_activity.requester_wait_time_sla_breached_fulfillment_count_by_agent, 0)
            as requester_wait_time_sla_breached_fulfillment_count_by_agent,
        coalesce(sla_activity.resolution_time_sla_breached_fulfillment_count_by_agent, 0) as resolution_time_sla_breached_fulfillment_count_by_agent,

        coalesce(sla_activity.first_reply_breach_unfulfilled_eod_count_by_agent, 0) as first_reply_breach_unfulfilled_eod_count_by_agent,
        coalesce(sla_activity.next_reply_breach_unfulfilled_eod_count_by_agent, 0) as next_reply_breach_unfulfilled_eod_count_by_agent,
        coalesce(sla_activity.requester_wait_time_breach_unfulfilled_eod_count_by_agent, 0)
            as requester_wait_time_breach_unfulfilled_eod_count_by_agent,
        coalesce(sla_activity.resolution_time_breach_unfulfilled_eod_count_by_agent, 0) as resolution_time_breach_unfulfilled_eod_count_by_agent,

        coalesce(sla_activity.first_reply_time_activations, 0) as first_reply_time_activations,
        coalesce(sla_activity.next_reply_time_activations, 0) as next_reply_time_activations,
        coalesce(sla_activity.requester_wait_time_activations, 0) as requester_wait_time_activations,
        coalesce(sla_activity.resolution_time_activations, 0) as resolution_time_activations,

        coalesce(sla_activity.first_reply_time_sla_not_breached_fulfillment_count_by_agent, 0)
            as first_reply_time_sla_not_breached_fulfillment_count_by_agent,
        coalesce(sla_activity.next_reply_time_sla_not_breached_fulfillment_count_by_agent, 0)
            as next_reply_time_sla_not_breached_fulfillment_count_by_agent,
        coalesce(sla_activity.requester_wait_time_sla_not_breached_fulfillment_count_by_agent, 0)
            as requester_wait_time_sla_not_breached_fulfillment_count_by_agent,
        coalesce(sla_activity.resolution_time_sla_not_breached_fulfillment_count_by_agent, 0)
            as resolution_time_sla_not_breached_fulfillment_count_by_agent,
        coalesce(sla_activity.periodic_update_time_sla_not_breached_fulfillment_count_by_agent, 0)
            as periodic_update_time_sla_not_breached_fulfillment_count_by_agent,

        -- c.changes on ticket
        coalesce(solved.times_solved_by_agent, 0) as times_solved_by_agent,
        coalesce(assigned.times_assigned_to_agent, 0) as times_assigned_to_agent,
        coalesce(assigned.times_handled_by_agent, 0) as times_handled_by_agent,
        coalesce(productivity.productivity_actions_by_agent, 0) as productivity_actions_by_agent,

        -- d. Comment count
        coalesce(comments.count_public_comments, 0) as public_comment_count_by_agent,
        coalesce(comments.count_internal_comments, 0) as internal_comment_count_by_agent,

        -- e. CSAT, AISAT and QA
        iff(
            t.csat_inserted_date = date_spine.date and t.csat_user_id = ta.user_id,
            t.agent_csat_score, null
        ) as ticket_csat_score_for_agent,
        aisat.agent_aisat_score as ticket_aisat_score_for_agent, --assigned to same as csat or agent who solved
        qa.qa_score as agent_qa_score,

        -- f. escalations
        coalesce(escalations.zendesk_escalations, 0) as escalations_to_zd_by_agent,
        coalesce(escalations.jira_escalations, 0) as escalations_to_jira_by_agent,
        coalesce(escalations.zendesk_incorrect_escalations, 0) as incorrect_escalations_to_zd_by_agent,
        coalesce(escalations.jira_incorrect_escalations, 0) as incorrect_escalations_to_jira_by_agent,

        -- g. internal help
        coalesce(ih_requests.ih_requests, 0) as ih_requests_by_agent,
        coalesce(ih_requests.assistance_ih_requests, 0) as assistance_ih_requests_by_agent,
        coalesce(ih_requests.reassignment_ih_requests, 0) as reassignment_ih_requests_by_agent,

        -- Falcon flags
        max(sla_activity.days_since_frt_first_breached_and_still_unreplied) as days_since_frt_first_breached_and_still_unreplied,
        max(sla_activity.days_since_nrt_first_breached_and_still_unreplied) as days_since_nrt_first_breached_and_still_unreplied,
        max(case
            when daily_update.ticket_status not in ('solved', 'closed', 'deleted') and t.is_long_process = false
            -- if the ticket is solved at the end of the day, mark this field as null (even if its reopened the next day)
            -- this is so that the agents assigned on these days are not penalised for tickets reopening the next day
                then sla_activity.days_since_tpt_first_breached_and_still_unsolved
        end) as days_since_tpt_first_breached_and_still_unsolved,
        max(sla_activity.business_days_since_frt_first_breached_and_still_unreplied) as business_days_since_frt_first_breached_and_still_unreplied,
        max(sla_activity.business_days_since_nrt_first_breached_and_still_unreplied) as business_days_since_nrt_first_breached_and_still_unreplied,
        max(case
            when daily_update.ticket_status not in ('solved', 'closed', 'deleted') and t.is_long_process = false
            -- if the ticket is solved at the end of the day, mark this field as null (even if its reopened the next day)
            -- this is so that the agents assigned on these days are not penalised for tickets reopening the next day
                then sla_activity.business_days_since_tpt_first_breached_and_still_unsolved
        end) as business_days_since_tpt_first_breached_and_still_unsolved,

        -- Booleans
        (t.created_date = date_spine.date) as is_ticket_created,
        coalesce(solved.was_first_solved_by_agent, false) as was_first_solved_by_agent,
        coalesce(solved.was_finally_solved_by_agent, false) as was_finally_solved_by_agent,
        coalesce(escalations.was_first_escalated_by_agent, false) as was_first_escalated_by_agent,
        (qa.ticket_id is not null) as has_qa,
        qa.is_qa_passed,
        coalesce(
            agent_user_id = daily_update.assigned_user_id and daily_update.assigned_user_id != 'no_user_attributed',
            false
        ) as is_agent_assigned

    from
        date_spine
        -- ensures that ticket ids are only joined on the days between the start and end date
        inner join tickets as t
            on date_spine.date between date(t.custom_start_date) and date(t.custom_end_date)
        -- joins the ticket reopenings on the days when it happened
        left join reopened_tickets as r
            on
                t.ticket_id = r.ticket_id
                and date_spine.date = r.reopened_date
        -- joins the user ids onto the tickets on the days when an activity for that user has happened
        left join ticket_activity_joined as ta
            on
                t.ticket_id = ta.ticket_id
                and date_spine.date = ta.date

        left join sla_daily_activity as sla_activity
            on
                t.ticket_id = sla_activity.ticket_id
                and date_spine.date = sla_activity.d_date
                and ta.user_id = sla_activity.sla_agent_user_id
        -- joins solved tickets count for each ticket x user on the day that it happened
        left join solved_tickets as solved
            on
                t.ticket_id = solved.ticket_id
                and date_spine.date = solved.solved_date
                and ta.user_id = solved.assigned_user_id
        -- joins ticket assignee counts for each ticket x user on the day that it happened
        left join assigned_users as assigned
            on
                t.ticket_id = assigned.ticket_id
                and date_spine.date = assigned.assigned_date
                and ta.user_id = assigned.assigned_user_id
        -- joins comment count for each ticket x user on the day that it happened
        left join ticket_comment_count as comments
            on
                t.ticket_id = comments.ticket_id
                and date_spine.date = comments.comment_created_date
                and ta.user_id = comments.commenter_user_id
        -- joins QA scores for each ticket x user on the day that it happened
        left join ticket_qa_scores as qa
            on
                t.ticket_id = qa.ticket_id
                and date_spine.date = qa.qa_completed_date
                and ta.user_id = qa.reviewee_zendesk_user_id
        -- joins escalations for each ticket x user on the day that it happened
        left join ticket_escalations as escalations
            on
                t.ticket_id = escalations.ticket_id
                and date_spine.date = escalations.escalation_date
                and ta.user_id = escalations.escalation_user_id
        -- joins internal help for each ticket x user on the day that it happened
        left join internal_help_requests as ih_requests
            on
                t.ticket_id = ih_requests.ticket_id
                and date_spine.date = ih_requests.internal_help_date
                and ta.user_id = ih_requests.internal_help_user_id
        -- joins aisat tickets count for each ticket x user on the day that it happened
        left join ticket_aisat_scores as aisat
            on
                t.ticket_id = aisat.ticket_id
                and date_spine.date = aisat.aisat_created_date
                and ta.user_id = aisat.aisat_user_id
        -- joins productivity tickets count for each ticket x user on the day that it happened
        left join productivity_actions as productivity
            on
                t.ticket_id = productivity.ticket_id
                and date_spine.date = productivity.productivity_date
                and ta.user_id = productivity.assigned_user_id
        -- joins the ticket state EOD for each day that its active (between the valid from and valid to dates)
        left join last_daily_updates as daily_update
            on
                t.ticket_id = daily_update.ticket_id
                and date_spine.date between date(daily_update.valid_from_date) and date(daily_update.valid_to_date)


    where not t.exclude_from_analytics = true -- filter out spam tickets and those closed in less than 1 second

    group by all
)

select *
from final
