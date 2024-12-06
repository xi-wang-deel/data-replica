--int_zendesk_support_deel__slas.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['zendesk_support']
) }}

/*
 Below are the core SLA policies that we want to track. These should cover all tickets
 */
{% set core_sla_names =
    (
    'L2 SLA',
    '5 Days - Long Process SLA',
    'Support SLA (Client & Country Chats)',
    'Support SLA (Client & Country Emails)',
    'Support SLA (Client & Country Emails) (For Internal Help)',
    'Support SLA (Core Emails)',
    'Support SLA (Core Emails) (For Internal Help)',
    'Support SLA (Core chats)',
    'Support L1 Reopenings',
    'SLA 2.0 with Priority L2/3 (L2 & Country L2 Emails)',
    'SLA 2.0 with Priority L1 (Core, Client and Country L1 Emails)'
    )
%}

/*
 Below are the core 4 SLA metrics that we want to track for each ticket.
 Requester wait time = Total processing time
 */
{% set core_sla_metrics =
    (
    'first_reply_time',
    'next_reply_time',
    'requester_wait_time',
    'resolution_time'
    )
%}

with comments as (
    select *
    from {{ ref('int_zendesk_support_deel__tickets_base_conversation') }}
    -- only agent public comments count towards SLA fulfillment see documentation here https://support.zendesk.com/hc/en-us/articles/4408829459866-Defining-SLA-policies
    where is_public = true and role = 'agent'
),

events_history as ( -- CTE to bring in events history. This is mainly used to pull the cx_volume flag and timestamps for response for CX FRT, as well as get breach assignees.
    select *
    from {{ ref('int_zendesk_support_deel__events_history') }}
),

tickets_base as ( -- CTE to get the channel for the ticket. Used to assign the target action time for CX.
    select
        ticket_id,
        via_channel_category
    from {{ ref('base_zendesk_support_deel__tickets') }}
),

embedded_slas as (
    select
        slas.ticket_id,
        null as event_history_unique_id,
        slas.instance_id,
        slas.metric,
        slas.sla_name,
        slas.sla_target_in_minutes,
        iff(slas.is_metric_timer_still_counting, null, slas.last_calendar_minutes_used_to_fulfill_sla) as calendar_minutes_used_to_fulfill_sla,
        iff(slas.is_metric_timer_still_counting, null, slas.last_business_minutes_used_to_fulfill_sla) as business_minutes_used_to_fulfill_sla,
        slas.paused_minutes,
        slas.metric_duration_seconds,
        slas.metric_duration_business_seconds,
        slas.metric_activated_at,
        slas.is_target_in_business_hours,
        iff(slas.is_metric_timer_still_counting, null, slas.metric_last_fulfilled_at) as metric_fulfilled_at_base,
        slas.sla_breached_at,
        slas.is_sla_policy_applied,
        slas.is_metric_timer_still_counting,
        'sla_policy' as metric_source,
        slas.unique_key,
        min(comments.created) as first_comment
    from {{ ref('int_zendesk_support_deel__embedded_slas') }} as slas

        left join comments
            on
                slas.ticket_id = comments.ticket_id
                and slas.metric = 'first_reply_time'
                and slas.metric_activated_at < comments.created

    group by all
),

cx_action_times as (
/*
    This CTE calculates some manual SLAs that are specific to CX.
    This is because the team wants to measure the time taken for the agent to action each time the ticket is opened.
    Therefore this CTE uses the events history data to calculate the SLA data for "cx volume" events (ie. reopenings)
    */
    select
        events.ticket_id,
        events.event_history_unique_id,
        row_number() over (partition by events.ticket_id order by events.event_started_at) as instance_id,
        'action_time' as metric,
        'Support L1 Reopenings' as sla_name,
        case
            when tickets.via_channel_category = 'email'
                then 480
            when tickets.via_channel_category in ('native_messaging')
                then 2
            else 1440
        end as sla_target_in_minutes,
        datediff(minute, events.event_started_at, events.agent_response_at) as calendar_minutes_used_to_fulfill_sla,
        {{ datediff_hours_excluding_weekends('events.event_started_at', 'events.agent_response_at') }} * 60 as business_minutes_used_to_fulfill_sla,
        0 as paused_minutes,
        datediff(second, events.event_started_at, events.agent_response_at) as metric_duration_seconds,
        {{ datediff_seconds_excluding_weekends('events.event_started_at', 'events.agent_response_at') }} as metric_duration_business_seconds,
        events.event_started_at as metric_activated_at,
        false as is_target_in_business_hours,
        events.agent_response_at as metric_fulfilled_at_base,
        dateadd(minute, sla_target_in_minutes, events.event_started_at) as sla_target_at,
        iff(coalesce(events.agent_response_at, current_timestamp) > sla_target_at, sla_target_at, null) as sla_breached_at,
        false as is_sla_policy_applied,
        events.agent_response_at is null as is_metric_timer_still_counting,
        'manual' as metric_source,
        {{ dbt_utils.generate_surrogate_key(['events.ticket_id', 'instance_id', 'metric']) }} as unique_key,
        null as first_comment

    from
        events_history as events
        left join tickets_base as tickets
            on events.ticket_id = tickets.ticket_id

    where
        events.is_cx_volume = true
        -- we only want the events where the author of the event is not an end user.
        -- This is because events triggered by the end-user should always be replies, therefore this will be captured by reply time metrics.
        and events.author_role != 'end-user'
),

merged_slas as (
    select *
    from embedded_slas

    union all

    select * exclude sla_target_at
    from cx_action_times
),

final as (

    select

    -- IDs
        slas.unique_key,
        slas.ticket_id,
        slas.instance_id,
        max_by(breach_assignee.event_starting_value_raw::string, breach_assignee.event_started_at) as sla_breach_assignee_id,
        max_by(fulfill_assignee.event_starting_value_raw::string, fulfill_assignee.event_started_at) as metric_fulfilled_assignee_id,

        -- Strings
        slas.metric,
        slas.sla_name,
        max_by(breach_assignee.event_starting_value_name, breach_assignee.event_started_at) as sla_breach_assignee_name,
        max_by(fulfill_assignee.event_starting_value_name, fulfill_assignee.event_started_at) as metric_fulfilled_assignee_name,
        slas.metric_source,
        case
            when slas.is_sla_policy_applied
                then 'sla_policy'
            when slas.sla_target_in_minutes is not null and slas.metric_source = 'manual'
                then 'manual'
        end as sla_source,

        -- Numerics
        slas.sla_target_in_minutes,
        case
            when slas.metric in ('next_reply_time', 'first_reply_time')
                then slas.metric_duration_seconds
            else slas.calendar_minutes_used_to_fulfill_sla * 60
        end as calendar_seconds_used_to_fulfill_sla,
        (case
            when slas.metric in ('next_reply_time', 'first_reply_time')
                then slas.metric_duration_business_seconds
            else slas.business_minutes_used_to_fulfill_sla * 60
        end)::numeric as business_seconds_used_to_fulfill_sla,
        slas.calendar_minutes_used_to_fulfill_sla,
        slas.business_minutes_used_to_fulfill_sla::numeric as business_minutes_used_to_fulfill_sla,

        -- Booleans
        (slas.sla_breached_at is not null) as is_sla_breached,
        -- comments are brought in to fix any occasions where the SLA events have not accurately captured first replies
        (coalesce(slas.metric_fulfilled_at_base, slas.first_comment) is not null) as is_metric_fulfilled,
        slas.is_metric_timer_still_counting,
        (slas.sla_target_in_minutes is not null) as has_sla_target,
        slas.is_target_in_business_hours,
        case
            when slas.sla_name in {{ core_sla_names }} and slas.metric in {{ core_sla_metrics }}
                then true
            else false
        end as is_core_sla_metric,

        -- Dates


        -- Timestamps
        slas.metric_activated_at,
        coalesce(slas.metric_fulfilled_at_base, slas.first_comment) as metric_fulfilled_at,
        slas.sla_breached_at

    -- Semi-structured data


    from
        merged_slas as slas

        -- join to get the assigned user at the time that the metric was breached
        left join events_history as breach_assignee
            on
                breach_assignee.event_category = 'assign'
                and slas.ticket_id = breach_assignee.ticket_id
                and slas.sla_breached_at >= breach_assignee.event_started_at

        -- join to get the assigned user at the time that the metric was fulfilled
        left join events_history as fulfill_assignee
            on
                fulfill_assignee.event_category = 'assign'
                and slas.ticket_id = fulfill_assignee.ticket_id
                and metric_fulfilled_at >= fulfill_assignee.event_started_at

        group by all
)

select *
from final
