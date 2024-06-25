--base_zendesk_support_deel__slas.sql

{{ config(
    materialized = 'table',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with all_metric_events as (
    select *
    from {{ ref('stg_api_zendesk_support_deel__all_metric_events') }}
),

base_events as (
    select
        ticket_id,
        metric,
        instance_id,
        event_type,
        min(event_time) as timestamp
    from
        all_metric_events
    group by 1, 2, 3, 4
),

pivot_event_to_ticket as (
    select
        ticket_id,
        metric,
        instance_id,
        apply_sla,
        fulfill,
        breach,
        update_status

    from base_events
        pivot (min(timestamp) for event_type in ('apply_sla', 'fulfill', 'breach', 'update_status'))
            as p (ticket_id, metric, instance_id, apply_sla, fulfill, breach, update_status)
    order by ticket_id --noqa: AM06
),

union_events_to_slas as (
    select
        b.ticket_id,
        b.metric,
        b.instance_id,
        b.apply_sla,
        b.fulfill,
        b.breach,
        b.update_status,
        max(me2.status) as status,
        max(me2.sla) as sla
    from
        pivot_event_to_ticket as b
        left join all_metric_events as me2
            on
                b.ticket_id = me2.ticket_id
                and b.metric = me2.metric
                and b.instance_id = me2.instance_id
                and me2.event_type in ('apply_sla', 'update_status')
    where b.instance_id != 0 and b.apply_sla is not null
    group by 1, 2, 3, 4, 5, 6, 7
)

select

    -- IDs
    {{ dbt_utils.generate_surrogate_key(['a.ticket_id', 'a.instance_id', 'a.metric']) }} as unique_key,
    a.ticket_id,
    a.instance_id,

    -- Strings
    a.metric,
    parse_json(replace(a.sla, 'None', 'null')):policy:title::text as sla_name,

    -- Numerics
    parse_json(replace(a.sla, 'None', 'null')):target::number as sla_target_in_minutes,
    parse_json(replace(a.status, 'None', 'null')):calendar::number as calendar_minutes_used_to_fullfill_sla,
    parse_json(replace(a.status, 'None', 'null')):business::number as business_minutes_used_to_fulfill_sla,

    -- Booleans


    -- Dates


    -- Timestamps
    a.apply_sla as sla_applied_at,
    a.fulfill as sla_fullfilled_at,
    a.breach as sla_breached_at,
    a.update_status as last_status_update_at

    -- Semi-structured data


from
    union_events_to_slas as a
