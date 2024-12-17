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

slas as (
    select *
    from {{ ref('int_zendesk_support_deel__slas') }}
),

events_history as (
    select
        *,
        row_number()
            over (partition by ticket_id, date_trunc('day', event_started_at) order by event_started_at desc, tickets_field_history_unique_id asc)
            as daily_activity_order_desc
    from {{ ref('int_zendesk_support_deel__events_history') }}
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

sla_breaches as (
    select
        *,
        lead(sla_breached_at) over (partition by ticket_id, metric order by sla_breached_at) as next_instance_breached_at,
        date_trunc('day', sla_breached_at) as sla_breached_date,
        -- next_instance_breached_at needs to be included in this coalesce for the edge cases where two SLAs overlap in a day
        coalesce(
            dateadd(day, -1, metric_fulfilled_at), -- when metric is fulfilled, stop the flag the previous day
            next_instance_breached_at,
            current_timestamp
        ) as sla_end_at,
        dateadd(hour, 24, sla_breached_at) as sla_breached_at_plus_24_hours, -- this is the time that the first RT Falcon flag would be raised if the SLA is not fulfilled
        iff(sla_breached_at_plus_24_hours < sla_end_at, sla_breached_at_plus_24_hours, null) as falcon_first_flagged_at,
        date_trunc('day', falcon_first_flagged_at) as falcon_first_flagged_date,
        case
            when date(sla_end_at) = date(next_instance_breached_at)
                then date(sla_end_at) - interval '1 day'
            else date(sla_end_at)
        end as sla_end_date
    from slas
    where is_sla_breached = true
),

ticket_escalations as ( --TODO: configure metrics for ticket movements
    select
        ticket_id,
        min_by(author_user_id, event_started_at)::string as first_escalation_user_id,
        min(event_started_at) as first_escalated_at
    from
        events_history
    where event_category = 'escalation'
    group by all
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
        coalesce(nullif(escalations.first_escalation_user_id::string, '-1'), 'no_user_attributed') as first_escalation_assignee_id,
        coalesce(nullif(tickets_base.csat_owner_agent_id, '-1'), 'no_user_attributed') as csat_user_id,
        tickets_base.ticket_linked_organization_id,
        date_trunc('day', escalations.first_escalated_at) as first_escalated_date,
        date_trunc('day', tickets_base.created_at) as created_date,
        date_trunc('day', tickets_base.csat_inserted_at) as csat_inserted_date,
        created_date as custom_start_date,
        coalesce(end_date.ticket_closed_date, current_date) as custom_end_date,
        tickets_base.status,
        tickets_base.business_unit,
        tickets_base.primary_product_code,
        tickets_base.custom_product_team,
        tickets_base.agent_csat_score,
        contains(tickets_base.all_tags_aggregated, 'long_process') as is_long_process
    from
        tickets_base
        left join end_date
            on tickets_base.ticket_id = end_date.ticket_id
        left join ticket_escalations as escalations
            on tickets_base.ticket_id = escalations.ticket_id
),

ticket_sla_breach_count as ( -- aggregates SLA breach count on a ticket x assignee x day level
    select
        ticket_id,
        -- adding no_user_attributed means when there's no agent assigned means that we still capture these actions
        coalesce(nullif(sla_breach_assignee_id, '-1'), 'no_user_attributed') as sla_breach_assignee_id,
        sla_breached_date,
        count_if(metric = 'first_reply_time') as first_reply_breach_count,
        count_if(metric = 'next_reply_time') as next_reply_breach_count,
        count_if(metric = 'requester_wait_time') as requester_wait_time_breach_count,
        count_if(metric = 'resolution_time') as resolution_time_breach_count,
        count_if(
            metric = 'first_reply_time' -- second clause checks if the metric is still unfulfilled, or was not fulfilled on the day of the breach
            and (is_metric_fulfilled = false or sla_breached_at::date < metric_fulfilled_at::date)
        ) as first_reply_breach_unfulfilled_eod_count,
        count_if(
            metric = 'next_reply_time'
            and (is_metric_fulfilled = false or sla_breached_at::date < metric_fulfilled_at::date)
        ) as next_reply_breach_unfulfilled_eod_count,
        count_if(
            metric = 'requester_wait_time'
            and (is_metric_fulfilled = false or sla_breached_at::date < metric_fulfilled_at::date)
        ) as requester_wait_time_breach_unfulfilled_eod_count,
        count_if(
            metric = 'resolution_time'
            and (is_metric_fulfilled = false or sla_breached_at::date < metric_fulfilled_at::date)
        ) as resolution_time_breach_unfulfilled_eod_count
    from
        sla_breaches
    group by 1, 2, 3
),

ticket_sla_fulfillments as (
    select
        ticket_id,
        -- adding no_user_attributed means when there's no agent assigned means that we still capture these actions
        coalesce(nullif(metric_fulfilled_assignee_id, '-1'), 'no_user_attributed') as metric_fulfilled_assignee_id,
        date_trunc('day', metric_fulfilled_at) as metric_fulfilled_date,
        count_if(metric = 'first_reply_time') as first_reply_time_sla_fulfilled_count,
        count_if(metric = 'next_reply_time') as next_reply_time_sla_fulfilled_count,
        count_if(metric = 'requester_wait_time') as requester_wait_time_sla_fulfilled_count,
        count_if(metric = 'resolution_time') as resolution_time_sla_fulfilled_count,
        count_if(metric = 'first_reply_time' and sla_breach_assignee_id = metric_fulfilled_assignee_id)
            as first_reply_time_sla_breached_fulfillment_count,
        count_if(metric = 'next_reply_time' and sla_breach_assignee_id = metric_fulfilled_assignee_id)
            as next_reply_time_sla_breached_fulfillment_count,
        count_if(metric = 'requester_wait_time' and sla_breach_assignee_id = metric_fulfilled_assignee_id)
            as requester_wait_time_sla_breached_fulfillment_count,
        count_if(metric = 'resolution_time' and sla_breach_assignee_id = metric_fulfilled_assignee_id)
            as resolution_time_sla_breached_fulfillment_count,
        sum(case when metric = 'first_reply_time' then business_seconds_used_to_fulfill_sla else 0 end) as total_business_seconds_used_to_fulfill_frt,
        sum(case when metric = 'next_reply_time' then business_seconds_used_to_fulfill_sla else 0 end) as total_business_seconds_used_to_fulfill_nrt,
        sum(case when metric = 'requester_wait_time' then business_seconds_used_to_fulfill_sla else 0 end)
            as total_business_seconds_used_to_fulfill_tpt,
        sum(case when metric = 'resolution_time' then business_seconds_used_to_fulfill_sla else 0 end) as total_business_seconds_used_to_fulfill_trt

    from slas
    where has_sla_target = true
    group by 1, 2, 3
),

overdues_reflags as (
/*
    This CTE creates rolling counts of overdue breaches. We use these counts for the Falcon project to monitor controls on agent responses.
    This controls are:
    FRT breach and still unreplied after 24 hours
    NRT breach and still unreplied after 24 hours
    TPT breach and still not solved after 24 hours

    This overdues CTE handles the first 3 of these controls.
    */
    select
        date_spine.date,
        overdues.ticket_id,
        case
            when overdues.metric = 'first_reply_time'
                then row_number() over (partition by overdues.ticket_id, overdues.metric, overdues.instance_id order by date_spine.date)
        end as days_since_frt_first_breached,
        case
            when overdues.metric = 'next_reply_time'
                then row_number() over (partition by overdues.ticket_id, overdues.metric, overdues.instance_id order by date_spine.date)
        end as days_since_nrt_first_breached,
        case
            when overdues.metric = 'requester_wait_time'
                then row_number() over (partition by overdues.ticket_id, overdues.metric, overdues.instance_id order by date_spine.date)
        end as days_since_tpt_first_breached,
        case
            when overdues.metric = 'first_reply_time'
                then
                    conditional_true_event(date_spine.day_of_week between 1 and 5)
                        over (partition by overdues.ticket_id, overdues.metric, overdues.instance_id order by date_spine.date)
        end as business_days_since_frt_first_breached,
        case
            when overdues.metric = 'next_reply_time'
                then
                    conditional_true_event(date_spine.day_of_week between 1 and 5)
                        over (partition by overdues.ticket_id, overdues.metric, overdues.instance_id order by date_spine.date)
        end as business_days_since_nrt_first_breached,
        case
            when overdues.metric = 'requester_wait_time'
                then
                    conditional_true_event(date_spine.day_of_week between 1 and 5)
                        over (partition by overdues.ticket_id, overdues.metric, overdues.instance_id order by date_spine.date)
        end as business_days_since_tpt_first_breached

    from date_spine

        left join sla_breaches as overdues
            on
                date_spine.date between date(overdues.falcon_first_flagged_date) and date(overdues.sla_end_date)
                and overdues.metric in ('first_reply_time', 'next_reply_time', 'requester_wait_time')

        left join tickets as tickets
            on overdues.ticket_id = tickets.ticket_id

    where
        tickets.is_long_process = false -- filter out long process tickets
),

assigned_users as (-- aggregates  ticket assignments x assignee x date
    select
        ticket_id,
        event_assigned_agent_id as assigned_user_id,
        date_trunc('day', event_started_at) as assigned_date,
        count(case when event_category = 'assign' then 1 end) as times_assigned_to_agent,
        count(case when event_category = 'handling' then 1 end) as times_handled_by_agent
    from
        events_history

    where
        event_category in ('assign', 'handling')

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
        count(event_starting_value_activity_rank_asc is not null) as times_reopened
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
        reviewee_zendesk_user_id,
        date_trunc('day', completed_at) as qa_completed_date,
        is_passed as is_qa_passed,
        score as qa_score

    from
        intryc_qa_evaluations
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
        event_assigned_agent_name as assigned_user_name,
        event_assigned_agent_id as assigned_user_id

    from
        events_history
    where daily_activity_order_desc = 1 -- filters for the last activity to happen on the ticket on a day (one row per ticket per day)

),

ticket_activity_joined as ( -- creates a ticket x user x date spine for the days that an "action" happened
    select
        ticket_id,
        assigned_user_id::string as user_id,
        assigned_date as date
    from
        assigned_users
    union
    select
        ticket_id,
        assigned_user_id::string as user_id,
        solved_date as date
    from
        solved_tickets
    union
    select
        ticket_id,
        sla_breach_assignee_id::string as user_id,
        sla_breached_date as date
    from
        ticket_sla_breach_count
    union
    select
        ticket_id,
        metric_fulfilled_assignee_id::string as user_id,
        metric_fulfilled_date as date
    from
        ticket_sla_fulfillments
    union
    select
        ticket_id,
        first_escalation_assignee_id::string as user_id,
        first_escalated_date as date
    from
        tickets
    union
    select
        ticket_id,
        csat_user_id::string as user_id,
        csat_inserted_date as date
    from
        tickets -- to be migrated to int_tickets_daily
    where agent_csat_score is not null
    union
    select
        ticket_id,
        commenter_user_id::string as user_id,
        comment_created_date as date
    from
        ticket_comment_count
    union
    select
        ticket_id,
        reviewee_zendesk_user_id::string as user_id,
        qa_completed_date as date
    from
        ticket_qa_scores
),

final as (
    select

        -- Primary ID
        {{ dbt_utils.generate_surrogate_key(['date_spine.date', 't.ticket_id', 'ta.user_id']) }} as ticket_agent_day_key,

        -- IDs
        {{ dbt_utils.generate_surrogate_key(['date_spine.date', 't.ticket_id']) }} as ticket_day_key,
        {{ dbt_utils.generate_surrogate_key(['date_spine.date', 'ta.user_id']) }} as agent_day_key,
        t.ticket_id,
        coalesce(ta.user_id, 'no_user_attributed') as agent_user_id, --
        daily_update.assigned_user_id as eod_assigned_agent_id,
        daily_update.assigned_group_id as eod_group_id,
        t.ticket_linked_organization_id,

        -- Strings
        daily_update.ticket_status as eod_status,
        daily_update.assigned_user_name as eod_assigned_agent_name,
        daily_update.assigned_group_name as eod_group_name,
        daily_update.assigned_group_category as eod_group_category,
        t.business_unit,
        t.primary_product_code,
        t.custom_product_team,

        -- Dates
        date_spine.date as d_date,

        -- Numerics
        date_spine.day as d_day_number,
        datediff('days', t.created_date, date_spine.date) as days_since_created, -- to be migrated to int_tickets_daily
        iff(date_spine.date >= t.first_escalated_date, datediff('days', t.first_escalated_date, date_spine.date), null) as days_since_first_escalated, -- to be migrated to int_tickets_daily
        coalesce(r.times_reopened, 0) as ticket_times_reopened,

        -- a.Metric timings
        iff(sla_fulfillments.first_reply_time_sla_fulfilled_count = 0, null, sla_fulfillments.total_business_seconds_used_to_fulfill_frt)
            as total_business_seconds_used_to_fulfill_frt,
        iff(sla_fulfillments.next_reply_time_sla_fulfilled_count = 0, null, sla_fulfillments.total_business_seconds_used_to_fulfill_nrt)
            as total_business_seconds_used_to_fulfill_nrt,
        iff(sla_fulfillments.requester_wait_time_sla_fulfilled_count = 0, null, sla_fulfillments.total_business_seconds_used_to_fulfill_tpt)
            as total_business_seconds_used_to_fulfill_tpt,
        iff(sla_fulfillments.resolution_time_sla_fulfilled_count = 0, null, sla_fulfillments.total_business_seconds_used_to_fulfill_trt)
            as total_business_seconds_used_to_fulfill_trt,

        -- b. SLA breaches and fulfillments
        coalesce(sla_fulfillments.first_reply_time_sla_fulfilled_count, 0) as first_reply_time_sla_fulfilled_count_by_agent,
        coalesce(sla_fulfillments.next_reply_time_sla_fulfilled_count, 0) as next_reply_time_sla_fulfilled_count_by_agent,
        coalesce(sla_fulfillments.requester_wait_time_sla_fulfilled_count, 0) as requester_wait_time_sla_fulfilled_count_by_agent,
        coalesce(sla_fulfillments.resolution_time_sla_fulfilled_count, 0) as resolution_time_sla_fulfilled_count_by_agent,

        coalesce(sla_breaches.first_reply_breach_count, 0) as first_reply_breach_count_by_agent,
        coalesce(sla_breaches.next_reply_breach_count, 0) as next_reply_breach_count_by_agent,
        coalesce(sla_breaches.requester_wait_time_breach_count, 0) as requester_wait_time_breach_count_by_agent,
        coalesce(sla_breaches.resolution_time_breach_count, 0) as resolution_time_breach_count_by_agent,

        coalesce(sla_fulfillments.first_reply_time_sla_breached_fulfillment_count, 0) as first_reply_time_sla_breached_fulfillment_count_by_agent,
        coalesce(sla_fulfillments.next_reply_time_sla_breached_fulfillment_count, 0) as next_reply_time_sla_breached_fulfillment_count_by_agent,
        coalesce(sla_fulfillments.requester_wait_time_sla_breached_fulfillment_count, 0)
            as requester_wait_time_sla_breached_fulfillment_count_by_agent,
        coalesce(sla_fulfillments.resolution_time_sla_breached_fulfillment_count, 0) as resolution_time_sla_breached_fulfillment_count_by_agent,

        coalesce(sla_breaches.first_reply_breach_unfulfilled_eod_count, 0) as first_reply_breach_unfulfilled_eod_count_by_agent,
        coalesce(sla_breaches.next_reply_breach_unfulfilled_eod_count, 0) as next_reply_breach_unfulfilled_eod_count_by_agent,
        coalesce(sla_breaches.requester_wait_time_breach_unfulfilled_eod_count, 0) as requester_wait_time_breach_unfulfilled_eod_count_by_agent,
        coalesce(sla_breaches.resolution_time_breach_unfulfilled_eod_count, 0) as resolution_time_breach_unfulfilled_eod_count_by_agent,

        -- c.changes on ticket
        coalesce(solved.times_solved_by_agent, 0) as times_solved_by_agent,
        coalesce(assigned.times_assigned_to_agent, 0) as times_assigned_to_agent,
        coalesce(assigned.times_handled_by_agent, 0) as times_handled_by_agent,

        -- d. Comment count
        coalesce(comments.count_public_comments, 0) as public_comment_count_by_agent,
        coalesce(comments.count_internal_comments, 0) as internal_comment_count_by_agent,

        -- e. CSAT and QA
        iff(
            t.csat_inserted_date = date_spine.date and t.csat_user_id = ta.user_id,
            t.agent_csat_score, null
        ) as ticket_csat_score_for_agent,
        qa.qa_score as agent_qa_score,

        -- Falcon flags
        max(overdues.days_since_frt_first_breached) as days_since_frt_first_breached_and_still_unreplied, -- max has be taken here as NRT and FRT can breach on the same day so this avoids duplicate rows
        max(overdues.days_since_nrt_first_breached) as days_since_nrt_first_breached_and_still_unreplied, -- max has be taken here as NRT and FRT can breach on the same day so this avoids duplicate rows
        case
            when daily_update.ticket_status not in ('solved', 'closed', 'deleted')
            -- if the ticket is solved at the end of the day, mark this field as null (even if its reopened the next day)
            -- this is so that the agents assigned on these days are not penalised for tickets reopening the next day
                then max(overdues.days_since_tpt_first_breached)
        end as days_since_tpt_first_breached_and_still_unsolved,
        max(overdues.business_days_since_frt_first_breached) as business_days_since_frt_first_breached_and_still_unreplied, -- max has be taken here as NRT and FRT can breach on the same day so this avoids duplicate rows
        max(overdues.business_days_since_nrt_first_breached) as business_days_since_nrt_first_breached_and_still_unreplied, -- max has be taken here as NRT and FRT can breach on the same day so this avoids duplicate rows
        case
            when daily_update.ticket_status not in ('solved', 'closed', 'deleted')
            -- if the ticket is solved at the end of the day, mark this field as null (even if its reopened the next day)
            -- this is so that the agents assigned on these days are not penalised for tickets reopening the next day
                then max(overdues.business_days_since_tpt_first_breached)
        end as business_days_since_tpt_first_breached_and_still_unsolved,

        -- Booleans
        (t.created_date = date_spine.date) as is_ticket_created,
        coalesce(solved.was_first_solved_by_agent, false) as was_first_solved_by_agent,
        coalesce(solved.was_finally_solved_by_agent, false) as was_finally_solved_by_agent,
        iff(
            t.first_escalated_date = date_spine.date and t.first_escalation_assignee_id = ta.user_id,
            true, false
        ) as is_first_escalated_by_agent,
        (qa.ticket_id is not null) as has_qa,
        qa.is_qa_passed,
        coalesce(agent_user_id = daily_update.assigned_user_id, false) as is_agent_assigned

    from
        date_spine
        -- ensures that ticket ids are only joined on the days between the start and end date
        left join tickets as t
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
        -- joins SLA breach count for each ticket x user on the day that it happened
        left join ticket_sla_breach_count as sla_breaches
            on
                t.ticket_id = sla_breaches.ticket_id
                and date_spine.date = sla_breaches.sla_breached_date
                and ta.user_id = sla_breaches.sla_breach_assignee_id
        -- joins SLA fulfilled count for each ticket x user on the day that it happened
        left join ticket_sla_fulfillments as sla_fulfillments
            on
                t.ticket_id = sla_fulfillments.ticket_id
                and date_spine.date = sla_fulfillments.metric_fulfilled_date
                and ta.user_id = sla_fulfillments.metric_fulfilled_assignee_id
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
        -- joins the ticket state EOD for each day that its active (between the valid from and valid to dates)
        left join last_daily_updates as daily_update
            on
                t.ticket_id = daily_update.ticket_id
                and date_spine.date between date(daily_update.valid_from_date) and date(daily_update.valid_to_date)
        -- joins the overdue flags for each ticket x day
        left join overdues_reflags as overdues
            on
                t.ticket_id = overdues.ticket_id
                and date_spine.date = overdues.date

    where t.ticket_id is not null

    group by all
)

select *
from final
