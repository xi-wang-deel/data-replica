--int_zendesk_support_deel__embedded_slas.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['zendesk_support']
) }}

with all_metric_events as (
    select
        *,
        case
            when metric = 'reply_time' and instance_id = 1
                then 'first_reply_time'
            when metric = 'reply_time' and instance_id > 1
                then 'next_reply_time'
            else metric
        end as metric_base,
        iff(metric = 'reply_time' and instance_id > 1, instance_id - 1, instance_id) as instance_id_base,
        datediff(second, event_at, next_event_at) as event_duration_seconds
    from {{ ref('stg_api_zendesk_support_deel__all_metric_events') }}
),

current_sla_target as (
    select *
    from {{ ref('stg_zendesk_support_deel__sla_policy_metric_history') }}
    where is_latest = true
),

ticket_priorities as (
    select
        ticket_id,
        max(priority) as priority
    from {{ ref('base_zendesk_support_deel__tickets') }}
    where priority is not null
    group by 1
),

base_events as (
    select
        ticket_id,
        metric_base as metric,
        instance_id_base as instance_id,
        coalesce(
            min(iff(event_type = 'activate', event_at, null)), -- using coalesce here because sometimes the activate event doesn't exist so its replaced with the apply sla event
            min(iff(event_type = 'apply_sla', event_at, null))
        ) as event_instance_activated_at,
        min(iff(event_type = 'fulfill', event_at, null)) as event_instance_first_fulfilled_at,
        max(iff(event_type = 'fulfill', event_at, null)) as event_instance_last_fulfilled_at,
        min(iff(event_type = 'breach', event_at, null)) as event_instance_first_breached_at,
        max(iff(event_type = 'breach', event_at, null)) as event_instance_last_breached_at,
        boolor_agg(event_type = 'apply_sla') as is_sla_policy_applied,
        count_if(event_type = 'pause') as times_paused,
        count_if(event_type = 'fulfill') as times_fulfilled,
        count_if(event_type = 'breach') as times_breached,
        max(iff(event_type = 'update_status' and metric_instance_event_order_desc = 1, status, null)) as last_status,
        max(iff(event_type = 'apply_sla', sla, null)) as sla,
        -- converts to minutes and floors to align with embedded sla calculations
        floor(sum(iff(event_type = 'pause', event_duration_seconds, null)) / 60) as paused_minutes,
        max_by(event_type, event_at) as last_event_type
    from
        all_metric_events
    group by all
),

rename_and_extract_jsons as (
    select
        ticket_id,
        instance_id,
        parse_json(replace(sla, 'None', 'null'))['policy']['id']::text as sla_policy_id,
        metric,
        parse_json(replace(sla, 'None', 'null'))['policy']['title']::text as sla_name,
        datediff(second, event_instance_activated_at, event_instance_last_fulfilled_at) as metric_duration_seconds,
        {{ datediff_seconds_excluding_weekends('event_instance_activated_at', 'event_instance_last_fulfilled_at') }}
            as metric_duration_business_seconds,
        floor(metric_duration_seconds / 60) as metric_duration_minutes, -- floor to align with embedded calc
        parse_json(replace(sla, 'None', 'null'))['target']::number as sla_target_in_minutes,
        parse_json(replace(last_status, 'None', 'null'))['calendar']::number as last_calendar_minutes_used_to_fulfill_sla,
        parse_json(replace(last_status, 'None', 'null'))['business']::number as last_business_minutes_used_to_fulfill_sla,
        times_paused,
        times_fulfilled,
        times_breached,
        coalesce(paused_minutes, 0) as paused_minutes,
        is_sla_policy_applied,
        last_event_type not in ('fulfill', 'update_status') as is_metric_timer_still_counting,
        parse_json(replace(sla, 'None', 'null'))['business_hours']::boolean as is_target_in_business_hours,
        event_instance_activated_at as metric_activated_at,
        event_instance_last_fulfilled_at as metric_last_fulfilled_at,
--         dateadd(minute, parse_json(replace(sla, 'None', 'null'))['target']::number, metric_activated_at) as sla_target_at,
        event_instance_first_breached_at as sla_breached_at
    from
        base_events as e

    where instance_id > 0
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['e.ticket_id', 'e.instance_id', 'e.metric']) }} as unique_key,
        e.ticket_id,
        e.instance_id,
        e.sla_policy_id,

        -- Strings
        e.metric,
        e.sla_name,


        -- Numerics
        e.metric_duration_seconds,
        e.metric_duration_business_seconds,
        e.metric_duration_minutes, -- floor to align with embedded calc
        e.sla_target_in_minutes,
        current_sla.target_in_minutes as current_sla_target_in_minutes,
        e.last_calendar_minutes_used_to_fulfill_sla,
        e.last_business_minutes_used_to_fulfill_sla,
        e.times_paused,
        e.times_fulfilled,
        e.times_breached,
        e.paused_minutes,

        -- Booleans
        e.is_sla_policy_applied,
        e.is_metric_timer_still_counting,
        e.is_target_in_business_hours,
        coalesce(current_sla.target_in_minutes = e.sla_target_in_minutes, false) as is_sla_same_as_current,

        -- Dates


        -- Timestamps
        e.metric_activated_at,
        e.metric_last_fulfilled_at,
        iff(
            e.is_target_in_business_hours,
            {{ add_minutes_excluding_weekends('e.metric_activated_at', 'current_sla.target_in_minutes') }},
            dateadd(minute, sla_target_in_minutes, e.metric_activated_at)
        ) as sla_target_at,
        iff(
            is_sla_same_as_current,
            sla_target_at,
            iff(
                e.is_target_in_business_hours,
                {{ add_minutes_excluding_weekends('e.metric_activated_at', 'current_sla.target_in_minutes') }},
                dateadd(minute, current_sla_target_in_minutes, e.metric_activated_at)
            )
        ) as current_sla_target_at,
        e.sla_breached_at,
--         case
--             when iff(e.is_target_in_business_hours, e.last_business_minutes_used_to_fulfill_sla, e.last_calendar_minutes_used_to_fulfill_sla) > current_sla_target_in_minutes
--             then current_sla_target_at
--             else null
--         end as current_sla_breached_at, -- this is not very accurate as it doesn't take business minutes or paused SLAs into account

        -- Semi-structured data
    from
        rename_and_extract_jsons as e

        left join ticket_priorities as t
            on e.ticket_id = t.ticket_id

        left join current_sla_target as current_sla -- join to get the CURRENT sla target that would have been applied to this ticket
            on e.sla_policy_id = current_sla.sla_policy_id
            and e.metric = current_sla.metric
            and t.priority = current_sla.priority
)

select *
from final
