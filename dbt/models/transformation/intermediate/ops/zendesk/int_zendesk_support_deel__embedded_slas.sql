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

final as (
    select

        -- IDs
        {{ dbt_utils.generate_surrogate_key(['ticket_id', 'instance_id', 'metric']) }} as unique_key,
        ticket_id,
        instance_id,
        parse_json(replace(sla, 'None', 'null'))['policy']['id']::text as sla_policy_id,

        -- Strings
        metric,
        parse_json(replace(sla, 'None', 'null'))['policy']['title']::text as sla_name,

        -- Numerics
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

        -- Booleans
        is_sla_policy_applied,
        last_event_type not in ('fulfill', 'update_status') as is_metric_timer_still_counting,
        parse_json(replace(sla, 'None', 'null'))['business_hours']::boolean as is_target_in_business_hours,

        -- Dates


        -- Timestamps
        event_instance_activated_at as metric_activated_at,
        event_instance_last_fulfilled_at as metric_last_fulfilled_at,
        dateadd(minute, sla_target_in_minutes, metric_activated_at) as sla_target_at,
        event_instance_first_breached_at as sla_breached_at

        -- Semi-structured data


    from
        base_events

    where instance_id > 0
)

select *
from final
