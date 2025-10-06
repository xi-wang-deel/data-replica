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

with agent_comments as (
    select *
    from {{ ref('int_zendesk_support_deel__tickets_base_conversation') }}
    -- only agent public comments count towards SLA fulfillment see documentation here https://support.zendesk.com/hc/en-us/articles/4408829459866-Defining-SLA-policies
    where is_public = true and role = 'agent'
),

all_comments as (
    select *
    from {{ ref('int_zendesk_support_deel__tickets_base_conversation') }}
    where is_public = true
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

ticket_movements as (
    select *
    from events_history
    where
        is_movement_event_category
),

root_ticket_mapping as (
    select distinct
        root_ticket_id,
        ticket_id
    from {{ ref('int_zendesk_support_deel__root_ticket_mapping') }}
),

embedded_slas as (
    select
        null as root_ticket_id,
        slas.ticket_id,
        null as event_history_unique_id,
        slas.instance_id,
        slas.metric,
        slas.sla_name,
        slas.sla_target_in_minutes,
        slas.current_sla_target_in_minutes,
        slas.is_sla_same_as_current,
        iff(slas.is_metric_timer_still_counting, null, slas.last_calendar_minutes_used_to_fulfill_sla) as calendar_minutes_used_to_fulfill_sla,
        iff(slas.is_metric_timer_still_counting, null, slas.last_business_minutes_used_to_fulfill_sla) as business_minutes_used_to_fulfill_sla,
        slas.paused_minutes,
        slas.metric_duration_seconds,
        slas.metric_duration_business_seconds,
        slas.metric_activated_at,
        slas.is_target_in_business_hours,
        iff(slas.is_metric_timer_still_counting, null, slas.metric_last_fulfilled_at) as metric_fulfilled_at_base,
        slas.sla_breached_at,
        slas.current_sla_target_at, -- this is not very accurate as it doesn't take business minutes or paused SLAs into account
        slas.is_sla_policy_applied,
        slas.is_metric_timer_still_counting,
        'sla_policy' as metric_source,
        'ticket' as metric_granularity,
        slas.unique_key,
        min(comments.created) as first_comment,
        null as soa_metric_fulfilled_assignee_id,
        null as soa_metric_fulfilled_assignee_name
    from {{ ref('int_zendesk_support_deel__embedded_slas') }} as slas

        left join agent_comments as comments
            on
                slas.ticket_id = comments.ticket_id
                and slas.metric = 'first_reply_time'
                and slas.metric_activated_at < comments.created

    group by all
),

speed_of_answer as (
/*
    This CTE calculates some manual SLAs that are specific to CX.
    This is because the team wants to measure the time taken for the agent to action each time the ticket is opened.
    Therefore this CTE uses the events history data to calculate the SLA data for "cx volume" events (ie. reopenings)
    */
    select
        null as root_ticket_id,
        events.ticket_id,
        events.event_history_unique_id,
        event_category_activity_rank_asc as instance_id,
        'speed_of_answer' as metric,
        'Speed of Answer' as sla_name,
        case
            when tickets.via_channel_category = 'email'
                then 480
            when tickets.via_channel_category in ('native_messaging')
                then 2
            else 1440
        end as sla_target_in_minutes,
        sla_target_in_minutes as current_sla_target_in_minutes,
        true as is_sla_same_as_current,
        datediff(minute, events.event_started_at, events.agent_response_at) as calendar_minutes_used_to_fulfill_sla,
        {{ datediff_hours_excluding_weekends('events.event_started_at', 'events.agent_response_at') }} * 60 as business_minutes_used_to_fulfill_sla,
        0 as paused_minutes,
        datediff(second, events.event_started_at, events.agent_response_at) as metric_duration_seconds,
        {{ datediff_seconds_excluding_weekends('events.event_started_at', 'events.agent_response_at') }} as metric_duration_business_seconds,
        events.event_started_at as metric_activated_at,
        false as is_target_in_business_hours,
        events.agent_response_at as metric_fulfilled_at_base,
        dateadd(minute, sla_target_in_minutes, events.event_started_at) as sla_target_at,
        dateadd(minute, current_sla_target_in_minutes, events.event_started_at) as current_sla_target_at,
        iff(coalesce(events.agent_response_at, current_timestamp) > sla_target_at, sla_target_at, null) as sla_breached_at,
        false as is_sla_policy_applied,
        events.agent_response_at is null as is_metric_timer_still_counting,
        'manual' as metric_source,
        'ticket' as metric_granularity,
        {{ dbt_utils.generate_surrogate_key(['events.ticket_id', 'instance_id', 'metric']) }} as unique_key,
        null as first_comment,
        event_starting_value_raw as soa_metric_fulfilled_assignee_id,
        event_starting_value_name as soa_metric_fulfilled_assignee_name

    from
        events_history as events
        left join tickets_base as tickets
            on events.ticket_id = tickets.ticket_id

    where
        events.event_category = 'assign'
        and events.agent_response_at is not null

    qualify
        row_number() over (partition by events.ticket_id order by events.event_started_at) = 1
),

support_case_nrt_base_calculations as (
    select
        r.root_ticket_id,
        c.ticket_id,
        c.role,
        c.is_public,
        c.is_consecutive_public_user_role,
        c.created as metric_activated_at,
        -- we only care about this metric for public, enduser and non followup comments
        case
            when c.role = 'end-user' and not c.is_consecutive_public_user_role and c.is_public
                then lead(case when c.role = 'agent' and c.is_public then c.created end) ignore nulls over (partition by r.root_ticket_id order by c.created)
        end as metric_fulfilled_at
    from
        all_comments as c
        inner join root_ticket_mapping as r -- only take tickets with a root_ticket (others have been removed as spam etc)
            on c.ticket_id::string = r.ticket_id::string
),

support_case_nrt as (
    select
        root_ticket_id,
        ticket_id,
        null as event_history_unique_id,
        row_number() over (partition by root_ticket_id order by metric_activated_at) as instance_id,
        'support_case_next_reply_time' as metric,
        null as sla_name,
        null as sla_target_in_minutes,
        null as current_sla_target_in_minutes,
        null as is_sla_same_as_current,
        datediff(minute, metric_activated_at, metric_fulfilled_at) as calendar_minutes_used_to_fulfill_sla,
        {{ datediff_hours_excluding_weekends('metric_activated_at', 'metric_fulfilled_at') }} * 60 as business_minutes_used_to_fulfill_sla,
        0 as paused_minutes,
        datediff(second, metric_activated_at, metric_fulfilled_at) as metric_duration_seconds,
        {{ datediff_seconds_excluding_weekends('metric_activated_at', 'metric_fulfilled_at') }} as metric_duration_business_seconds,
        metric_activated_at as metric_activated_at,
        false as is_target_in_business_hours,
        metric_fulfilled_at as metric_fulfilled_at_base,
        null as sla_breached_at,
        null as current_sla_target_at,
        false as is_sla_policy_applied,
        metric_fulfilled_at is null as is_metric_timer_still_counting,
        'manual' as metric_source,
        'support_case' as metric_granularity,
        {{ dbt_utils.generate_surrogate_key(['ticket_id', 'instance_id', 'metric']) }} as unique_key,
        null as first_comment,
        null as soa_metric_fulfilled_assignee_id,
        null as soa_metric_fulfilled_assignee_name

    from
        support_case_nrt_base_calculations

    where
        -- we only care about public end user comments that are not followups
        role = 'end-user' and not is_consecutive_public_user_role and is_public
),

support_case_time_to_close_base_calculations as (
    select
        root_ticket_id,
        min(event_started_at) as metric_activated_at,
        max(case when event_category_activity_rank_desc = 1 then event_ended_at end) as metric_fulfilled_at,
    from
        ticket_movements
    group by all
),

support_case_time_to_close as (
    select
        root_ticket_id,
        root_ticket_id as ticket_id,
        null as event_history_unique_id,
        1 as instance_id,
        'time_to_close' as metric,
        null as sla_name,
        null as sla_target_in_minutes,
        null as current_sla_target_in_minutes,
        null as is_sla_same_as_current,
        datediff(minute, metric_activated_at, metric_fulfilled_at) as calendar_minutes_used_to_fulfill_sla,
        {{ datediff_hours_excluding_weekends('metric_activated_at', 'metric_fulfilled_at') }} * 60 as business_minutes_used_to_fulfill_sla,
        0 as paused_minutes,
        datediff(second, metric_activated_at, metric_fulfilled_at) as metric_duration_seconds,
        {{ datediff_seconds_excluding_weekends('metric_activated_at', 'metric_fulfilled_at') }} as metric_duration_business_seconds,
        metric_activated_at as metric_activated_at,
        false as is_target_in_business_hours,
        metric_fulfilled_at as metric_fulfilled_at_base,
        null as sla_breached_at,
        null as current_sla_target_at,
        false as is_sla_policy_applied,
        metric_fulfilled_at is null as is_metric_timer_still_counting,
        'manual' as metric_source,
        'support_case' as metric_granularity,
        {{ dbt_utils.generate_surrogate_key(['ticket_id', 'instance_id', 'metric']) }} as unique_key,
        null as first_comment,
        null as soa_metric_fulfilled_assignee_id,
        null as soa_metric_fulfilled_assignee_name

    from
        support_case_time_to_close_base_calculations

),

merged_slas as (
    select *
    from embedded_slas

    union all

    select * exclude (sla_target_at)
    from speed_of_answer

    union all

    select *
    from support_case_nrt
    where instance_id > 1

    union all

    select *
    from support_case_time_to_close
),

sla_assignee_data as (

    select

        -- IDs
        slas.unique_key,
        slas.ticket_id,
        slas.instance_id,
        slas.event_history_unique_id,
        coalesce(slas.root_ticket_id, root.root_ticket_id) as root_ticket_id,
        max_by(breach_assignee.event_starting_value_raw::string, breach_assignee.event_started_at) as sla_breach_assignee_id,
        slas.soa_metric_fulfilled_assignee_id,
        max_by(fulfill_assignee.event_starting_value_raw::string, fulfill_assignee.event_started_at) as metric_fulfilled_assignee_id,

        -- Strings
        slas.metric,
        slas.sla_name,
        max_by(breach_assignee.event_starting_value_name, breach_assignee.event_started_at) as sla_breach_assignee_name,
        slas.soa_metric_fulfilled_assignee_name,
        max_by(fulfill_assignee.event_starting_value_name, fulfill_assignee.event_started_at) as metric_fulfilled_assignee_name,
        slas.metric_source,
        case
            when slas.is_sla_policy_applied
                then 'sla_policy'
            when slas.sla_target_in_minutes is not null and slas.metric_source = 'manual'
                then 'manual'
        end as sla_source,
        slas.metric_granularity,
        case
            when slas.metric in ('first_reply_time', 'next_reply_time')
                then 'reply_time'
            when slas.metric in ('requester_wait_time', 'agent_work_time')
                then 'processing_time'
            else slas.metric
        end as sla_category,

        -- Numerics
        slas.sla_target_in_minutes,
        slas.current_sla_target_in_minutes,
        case
            when slas.metric in ('next_reply_time', 'first_reply_time', 'support_case_next_reply_time', 'speed_of_answer') -- these aren't paused
                then slas.metric_duration_seconds
            else slas.calendar_minutes_used_to_fulfill_sla * 60
        end as calendar_seconds_used_to_fulfill_sla,
        (case
            when slas.metric in ('next_reply_time', 'first_reply_time', 'support_case_next_reply_time', 'speed_of_answer')
                then slas.metric_duration_business_seconds
            else slas.business_minutes_used_to_fulfill_sla * 60
        end)::numeric as business_seconds_used_to_fulfill_sla,
        slas.calendar_minutes_used_to_fulfill_sla,
        slas.business_minutes_used_to_fulfill_sla::numeric as business_minutes_used_to_fulfill_sla,

        -- Booleans
        (slas.sla_breached_at is not null) as is_sla_breached,
        iff(
            is_sla_same_as_current,
            is_sla_breached,
            coalesce(iff(
                slas.is_target_in_business_hours,
                business_seconds_used_to_fulfill_sla,
                calendar_seconds_used_to_fulfill_sla
            ) > (current_sla_target_in_minutes * 60), false) -- compares the seconds to fulfill sla to the current sla target, if no current sla target then no breach
        ) as is_current_sla_breached,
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
        slas.sla_breached_at,
        iff(
            is_sla_same_as_current,
            slas.sla_breached_at,
            case
                when is_current_sla_breached
                then current_sla_target_at
                else null
            end
        ) as current_sla_breached_at, -- this is not very accurate as it doesn't take or paused SLAs into account

    -- Semi-structured data


    from
        merged_slas as slas

        left join root_ticket_mapping as root
            on slas.ticket_id = root.ticket_id

        -- join to get the assigned user at the time that the metric was breached
        left join events_history as breach_assignee
            on
                breach_assignee.event_category in ('assign', 'unassign')
                and slas.ticket_id = breach_assignee.ticket_id
                and slas.sla_breached_at >= breach_assignee.event_started_at

        -- join to get the assigned user at the time that the metric was fulfilled
        left join events_history as fulfill_assignee
            on
                fulfill_assignee.event_category in ('assign', 'unassign')
                and slas.ticket_id = fulfill_assignee.ticket_id
                and metric_fulfilled_at >= fulfill_assignee.event_started_at

        group by all
),

final as (
    select

        -- IDs
        unique_key,
        ticket_id,
        instance_id,
        event_history_unique_id,
        root_ticket_id,
        sla_breach_assignee_id,
        coalesce(
            soa_metric_fulfilled_assignee_id::string,
            metric_fulfilled_assignee_id::string
        ) as metric_fulfilled_assignee_id,

        -- Strings
        metric,
        sla_name,
        sla_breach_assignee_name,
        coalesce(
            soa_metric_fulfilled_assignee_name,
            metric_fulfilled_assignee_name
        ) as metric_fulfilled_assignee_name,
        metric_source,
        sla_source,
        metric_granularity,
        sla_category,

        -- Numerics
        sla_target_in_minutes,
        current_sla_target_in_minutes,
        calendar_seconds_used_to_fulfill_sla,
        business_seconds_used_to_fulfill_sla,
        calendar_minutes_used_to_fulfill_sla,
        business_minutes_used_to_fulfill_sla,

        -- Booleans
        is_sla_breached,
        is_current_sla_breached,
        is_metric_fulfilled,
        is_metric_timer_still_counting,
        has_sla_target,
        is_target_in_business_hours,
        is_core_sla_metric,

        -- Dates


        -- Timestamps
        metric_activated_at,
        metric_fulfilled_at,
        sla_breached_at,
        current_sla_breached_at, -- this is not very accurate as it doesn't take or paused SLAs into account

    -- Semi-structured data


    from
        sla_assignee_data
)

select *
from final
