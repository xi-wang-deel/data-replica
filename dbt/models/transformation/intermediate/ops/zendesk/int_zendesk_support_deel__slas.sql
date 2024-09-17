--int_zendesk_support_deel__slas.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['zendesk_support']
) }}

with embedded_slas as (
    select
        ticket_id,
        instance_id,
        metric,
        sla_name,
        sla_target_in_minutes,
        calendar_minutes_used_to_fulfill_sla,
        business_minutes_used_to_fulfill_sla,
        paused_minutes,
        metric_duration_minutes,
        metric_activated_at,
        metric_fulfilled_at,
        sla_breached_at,
        is_sla_policy_applied,
        'sla_policy' as metric_source,
        unique_key
    from {{ ref('int_zendesk_support_deel__embedded_slas') }}
),

events_history as ( -- CTE to bring in events history. This is mainly used to pull the cx_volume flag and timestamps for response for CX FRT, as well as get breach assignees.
    select *
    from {{ ref('int_zendesk_support_deel__events_history') }}
),

tickets_base as ( -- CTE to get the channel for the ticket. Used to assign the target FRT for CX.
    select
        ticket_id,
        via_channel_category
    from {{ ref('base_zendesk_support_deel__tickets') }}
),

cx_frt as (
/*
    This CTE calculates some manual SLAs that are specific to CX FRT.
    This is because the team wants to measure each time the ticket is reopened from solved, not just when its first opened.
    Therefore this CTE uses the events history data to calculate the SLA data for "cx volume" events (ie. reopenings)
    */
    select
        events.ticket_id,
        row_number() over (partition by events.ticket_id order by events.event_started_at) as instance_id,
        'first_reply_time' as metric,
        'Support L1 Manual Reopened' as sla_name,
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
        calendar_minutes_used_to_fulfill_sla as metric_duration_minutes,
        events.event_started_at as metric_activated_at,
        events.agent_response_at as metric_fulfilled_at,
        dateadd(minute, sla_target_in_minutes, events.event_started_at) as sla_target_at,
        iff(coalesce(events.agent_response_at, current_timestamp) > sla_target_at, sla_target_at, null) as sla_breached_at,
        false as is_sla_policy_applied,
        'manual' as metric_source,
        {{ dbt_utils.generate_surrogate_key(['events.ticket_id', 'instance_id', 'metric']) }} as unique_key


    from
        events_history as events
        left join tickets_base as tickets
            on events.ticket_id = tickets.ticket_id

    where
        events.is_cx_volume = true

),

merged_slas as (
    select *
    from embedded_slas

    union all

    select * exclude sla_target_at
    from cx_frt
    where instance_id > 1
),

final as (

    select

    -- IDs
        slas.unique_key,
        slas.ticket_id,
        slas.instance_id,
        breach_assignee.event_starting_value_raw::string as sla_breach_assignee_id,


        -- Strings
        slas.metric,
        slas.sla_name,
        breach_assignee.event_starting_value_name as sla_breach_assignee_name,
        slas.metric_source,
        case
            when slas.is_sla_policy_applied
                then 'sla_policy'
            when slas.sla_target_in_minutes is not null and slas.metric_source = 'manual'
                then 'manual'
        end as sla_source,

        -- Numerics
        slas.sla_target_in_minutes,
        slas.calendar_minutes_used_to_fulfill_sla,
        slas.business_minutes_used_to_fulfill_sla::numeric as business_minutes_used_to_fulfill_sla,

        -- Booleans
        (slas.sla_breached_at is not null) as is_sla_breached,
        (slas.metric_fulfilled_at is not null) as is_metric_fulfilled,
        (slas.sla_target_in_minutes is not null) as has_sla_target,

        -- Dates


        -- Timestamps
        slas.metric_activated_at,
        slas.metric_fulfilled_at,
        slas.sla_breached_at

    -- Semi-structured data


    from
        merged_slas as slas

        left join events_history as breach_assignee
            on
                breach_assignee.event_category = 'assign'
                and slas.ticket_id = breach_assignee.ticket_id
                and slas.sla_breached_at >= breach_assignee.event_started_at

    -- qualify clause to get the latest assignee just before the sla breach time
    -- without this clause, we'd have multiple rows where the assignee changes between breaches
    qualify
        row_number() over (partition by slas.unique_key order by breach_assignee.event_started_at desc) = 1
)

select *
from final
