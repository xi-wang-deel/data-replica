-- int_zendesk_support_deel__agent_tickets_sla_daily_activity.sql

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

slas as (
    select *
    from {{ ref('int_zendesk_support_deel__slas') }}
    where
        metric_granularity = 'ticket'
        and metric in ('first_reply_time', 'next_reply_time', 'resolution_time', 'requester_wait_time', 'periodic_update_time', 'speed_of_answer')
),

date_spine as (
    select *
    from {{ ref('int_date') }}
    where date <= current_date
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
        count_if(metric = 'periodic_update_time') as periodic_update_time_breach_count,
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
        count_if(metric = 'first_reply_time' and not coalesce(sla_breach_assignee_id = metric_fulfilled_assignee_id, false))
            as first_reply_time_sla_not_breached_by_agent_fulfillment_count,
        count_if(metric = 'next_reply_time' and not coalesce(sla_breach_assignee_id = metric_fulfilled_assignee_id, false))
            as next_reply_time_sla_not_breached_by_agent_fulfillment_count,
        count_if(metric = 'requester_wait_time' and not coalesce(sla_breach_assignee_id = metric_fulfilled_assignee_id, false))
            as requester_wait_time_sla_not_breached_by_agent_fulfillment_count,
        count_if(metric = 'resolution_time' and not coalesce(sla_breach_assignee_id = metric_fulfilled_assignee_id, false))
            as resolution_time_sla_not_breached_by_agent_fulfillment_count,
        count_if(metric = 'periodic_update_time' and not coalesce(sla_breach_assignee_id = metric_fulfilled_assignee_id, false))
            as periodic_update_time_sla_not_breached_by_agent_fulfillment_count,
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
    where has_sla_target = true and is_metric_fulfilled = true
    group by 1, 2, 3
),

ticket_sla_activations as (
    select
        ticket_id,
        'no_user_attributed' as sla_activation_user_id,
        date_trunc('day', metric_activated_at) as sla_activated_date,
        count_if(metric = 'first_reply_time') as first_reply_time_activations,
        count_if(metric = 'next_reply_time') as next_reply_time_activations,
        count_if(metric = 'resolution_time') as resolution_time_activations,
        count_if(metric = 'requester_wait_time') as requester_wait_time_activations

    from
        slas
    where has_sla_target = true
    group by 1, 2, 3
),

ticket_metric_timings as (
    select
        slas.ticket_id,
        -- adding no_user_attributed means when there's no agent assigned means that we still capture these actions
        coalesce(nullif(metric_fulfilled_assignee_id, '-1'), 'no_user_attributed') as metric_fulfilled_assignee_id,
        date_trunc('day', slas.metric_fulfilled_at) as metric_fulfilled_date,
        sum(case when slas.metric = 'first_reply_time' then slas.business_seconds_used_to_fulfill_sla else 0 end)
            as total_business_seconds_used_to_fulfill_frt,
        sum(case when slas.metric = 'next_reply_time' then slas.business_seconds_used_to_fulfill_sla else 0 end)
            as total_business_seconds_used_to_fulfill_nrt,
        sum(case when slas.metric = 'requester_wait_time' then slas.business_seconds_used_to_fulfill_sla else 0 end)
            as total_business_seconds_used_to_fulfill_tpt,
        sum(case when slas.metric = 'resolution_time' then slas.business_seconds_used_to_fulfill_sla else 0 end)
            as total_business_seconds_used_to_fulfill_trt,
        sum(case when slas.metric = 'speed_of_answer' then slas.business_seconds_used_to_fulfill_sla else 0 end)
            as total_business_seconds_used_to_fulfill_speed_of_answer,
        sum(case when slas.metric in ('first_reply_time', 'next_reply_time') then slas.business_seconds_used_to_fulfill_sla else 0 end)
            as total_business_seconds_used_to_fulfill_rt,
        count(case when slas.metric = 'first_reply_time' then 1 end) as first_reply_time_fulfilled_instances,
        count(case when slas.metric = 'next_reply_time' then 1 end) as next_reply_time_fulfilled_instances,
        count(case when slas.metric = 'requester_wait_time' then 1 end) as requester_wait_time_fulfilled_instances,
        count(case when slas.metric = 'resolution_time' then 1 end) as resolution_time_fulfilled_instances,
        count(case when slas.metric = 'speed_of_answer' then 1 end) as speed_of_answer_fulfilled_instances,
        count(case when slas.metric in ('first_reply_time', 'next_reply_time') then 1 end) as reply_time_fulfilled_instances


    from slas
    where is_metric_fulfilled
    group by all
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
),

ticket_activity_joined as ( -- creates a ticket x user x date spine for the days that an "action" happened
    select
        ticket_id,
        sla_breach_assignee_id::string as user_id,
        sla_breached_date as date,
        'breach' as type
    from
        ticket_sla_breach_count
    union distinct
    select
        ticket_id,
        metric_fulfilled_assignee_id::string as user_id,
        metric_fulfilled_date as date,
        'fulfillment' as type
    from
        ticket_sla_fulfillments
    union distinct
    select
        ticket_id,
        sla_activation_user_id::string as user_id,
        sla_activated_date as date,
        'activation' as type
    from
        ticket_sla_activations
    union distinct
    select
        ticket_id,
        'no_user_attributed' as user_id,
        date as date,
        'overdue' as type
    from
        overdues_reflags
    union distinct
    select
        ticket_id,
        metric_fulfilled_assignee_id::string as user_id,
        metric_fulfilled_date as date,
        'timers' as type
    from
        ticket_metric_timings
),

final as (
    select

        -- Primary ID
        {{ dbt_utils.generate_surrogate_key(['ta.date', 'ta.ticket_id', 'ta.user_id']) }} as ticket_agent_day_key,

        -- IDs
        ta.ticket_id,
        coalesce(ta.user_id, 'no_user_attributed') as sla_agent_user_id,

        -- Strings
        listagg(ta.type, ', ') as sla_activity_types,

        -- Booleans

        -- Dates
        ta.date::date as d_date,

        -- Numerics

        -- a. Fulfilled instances
        metric_timings.first_reply_time_fulfilled_instances as first_reply_time_fulfilled_instances_by_agent,
        metric_timings.next_reply_time_fulfilled_instances as next_reply_time_fulfilled_instances_by_agent,
        metric_timings.reply_time_fulfilled_instances as reply_time_fulfilled_instances_by_agent,
        metric_timings.requester_wait_time_fulfilled_instances as requester_wait_time_fulfilled_instances_by_agent,
        metric_timings.resolution_time_fulfilled_instances as resolution_time_fulfilled_instances_by_agent,
        metric_timings.speed_of_answer_fulfilled_instances as speed_of_answer_fulfilled_instances_by_agent,

        -- b.Metric timings
        iff(metric_timings.first_reply_time_fulfilled_instances = 0, null, metric_timings.total_business_seconds_used_to_fulfill_frt)
            as total_business_seconds_used_to_fulfill_frt,
        iff(metric_timings.next_reply_time_fulfilled_instances = 0, null, metric_timings.total_business_seconds_used_to_fulfill_nrt)
            as total_business_seconds_used_to_fulfill_nrt,
        iff(metric_timings.reply_time_fulfilled_instances = 0, null, metric_timings.total_business_seconds_used_to_fulfill_rt)
            as total_business_seconds_used_to_fulfill_rt,
        iff(metric_timings.requester_wait_time_fulfilled_instances = 0, null, metric_timings.total_business_seconds_used_to_fulfill_tpt)
            as total_business_seconds_used_to_fulfill_tpt,
        iff(metric_timings.resolution_time_fulfilled_instances = 0, null, metric_timings.total_business_seconds_used_to_fulfill_trt)
            as total_business_seconds_used_to_fulfill_trt,
        iff(metric_timings.speed_of_answer_fulfilled_instances = 0, null, metric_timings.total_business_seconds_used_to_fulfill_speed_of_answer)
            as total_business_seconds_used_to_fulfill_speed_of_answer,

        -- c. SLA breaches and fulfillments
        sla_fulfillments.first_reply_time_sla_fulfilled_count as first_reply_time_sla_fulfilled_count_by_agent,
        sla_fulfillments.next_reply_time_sla_fulfilled_count as next_reply_time_sla_fulfilled_count_by_agent,
        sla_fulfillments.requester_wait_time_sla_fulfilled_count as requester_wait_time_sla_fulfilled_count_by_agent,
        sla_fulfillments.resolution_time_sla_fulfilled_count as resolution_time_sla_fulfilled_count_by_agent,

        sla_breaches.first_reply_breach_count as first_reply_breach_count_by_agent,
        sla_breaches.next_reply_breach_count as next_reply_breach_count_by_agent,
        sla_breaches.requester_wait_time_breach_count as requester_wait_time_breach_count_by_agent,
        sla_breaches.resolution_time_breach_count as resolution_time_breach_count_by_agent,
        sla_breaches.periodic_update_time_breach_count as periodic_update_time_breach_count_by_agent,

        sla_fulfillments.first_reply_time_sla_breached_fulfillment_count as first_reply_time_sla_breached_fulfillment_count_by_agent,
        sla_fulfillments.next_reply_time_sla_breached_fulfillment_count as next_reply_time_sla_breached_fulfillment_count_by_agent,
        sla_fulfillments.requester_wait_time_sla_breached_fulfillment_count as requester_wait_time_sla_breached_fulfillment_count_by_agent,
        sla_fulfillments.resolution_time_sla_breached_fulfillment_count as resolution_time_sla_breached_fulfillment_count_by_agent,

        sla_breaches.first_reply_breach_unfulfilled_eod_count as first_reply_breach_unfulfilled_eod_count_by_agent,
        sla_breaches.next_reply_breach_unfulfilled_eod_count as next_reply_breach_unfulfilled_eod_count_by_agent,
        sla_breaches.requester_wait_time_breach_unfulfilled_eod_count as requester_wait_time_breach_unfulfilled_eod_count_by_agent,
        sla_breaches.resolution_time_breach_unfulfilled_eod_count as resolution_time_breach_unfulfilled_eod_count_by_agent,

        sla_activations.first_reply_time_activations,
        sla_activations.next_reply_time_activations,
        sla_activations.requester_wait_time_activations,
        sla_activations.resolution_time_activations,

        sla_fulfillments.first_reply_time_sla_not_breached_by_agent_fulfillment_count as first_reply_time_sla_not_breached_fulfillment_count_by_agent,
        sla_fulfillments.next_reply_time_sla_not_breached_by_agent_fulfillment_count as next_reply_time_sla_not_breached_fulfillment_count_by_agent,
        sla_fulfillments.requester_wait_time_sla_not_breached_by_agent_fulfillment_count
            as requester_wait_time_sla_not_breached_fulfillment_count_by_agent,
        sla_fulfillments.resolution_time_sla_not_breached_by_agent_fulfillment_count as resolution_time_sla_not_breached_fulfillment_count_by_agent,
        sla_fulfillments.periodic_update_time_sla_not_breached_by_agent_fulfillment_count
            as periodic_update_time_sla_not_breached_fulfillment_count_by_agent,

        -- Falcon flags
        max(overdues.days_since_frt_first_breached) as days_since_frt_first_breached_and_still_unreplied, -- max has be taken here as NRT and FRT can breach on the same day so this avoids duplicate rows
        max(overdues.days_since_nrt_first_breached) as days_since_nrt_first_breached_and_still_unreplied, -- max has be taken here as NRT and FRT can breach on the same day so this avoids duplicate rows
        max(overdues.days_since_tpt_first_breached) as days_since_tpt_first_breached_and_still_unsolved,
        max(overdues.business_days_since_frt_first_breached) as business_days_since_frt_first_breached_and_still_unreplied, -- max has be taken here as NRT and FRT can breach on the same day so this avoids duplicate rows
        max(overdues.business_days_since_nrt_first_breached) as business_days_since_nrt_first_breached_and_still_unreplied, -- max has be taken here as NRT and FRT can breach on the same day so this avoids duplicate rows
        max(overdues.business_days_since_tpt_first_breached) as business_days_since_tpt_first_breached_and_still_unsolved



    from
        ticket_activity_joined as ta
        -- joins SLA breach count for each ticket x user on the day that it happened
        left join ticket_sla_breach_count as sla_breaches
            on
                ta.ticket_id = sla_breaches.ticket_id
                and ta.date = sla_breaches.sla_breached_date
                and ta.user_id = sla_breaches.sla_breach_assignee_id
        -- joins SLA fulfilled count for each ticket x user on the day that it happened
        left join ticket_sla_fulfillments as sla_fulfillments
            on
                ta.ticket_id = sla_fulfillments.ticket_id
                and ta.date = sla_fulfillments.metric_fulfilled_date
                and ta.user_id = sla_fulfillments.metric_fulfilled_assignee_id
        -- joins SLA activations for each ticket x user on the day that it happened
        left join ticket_sla_activations as sla_activations
            on
                ta.ticket_id = sla_activations.ticket_id
                and ta.date = sla_activations.sla_activated_date
                and ta.user_id = sla_activations.sla_activation_user_id
        -- joins metric timings for each ticket x user on the day that it happened
        left join ticket_metric_timings as metric_timings
            on
                ta.ticket_id = metric_timings.ticket_id
                and ta.date = metric_timings.metric_fulfilled_date
                and ta.user_id = metric_timings.metric_fulfilled_assignee_id
        -- joins the overdue flags for each ticket x day
        left join overdues_reflags as overdues
            on
                ta.ticket_id = overdues.ticket_id
                and ta.date = overdues.date

    where ta.ticket_id is not null

    group by all
)

select *
from final

/*
 fix issue where we need a user id for each falcon flag row and how to join this into main model.
 should we put all user agnostic data on 'no_user_attributed' row=
 */
