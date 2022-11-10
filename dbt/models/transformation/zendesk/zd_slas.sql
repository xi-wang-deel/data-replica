{{ config(
    materialized = "table",
    schema = "zendesk",
    tags = ["zendesk_support"]
) }}

with base as (
    select
        ticket_id,
        metric,
        instance_id,
        event_type,
        min(event_time) as timestamp
    from
         {{ ref('zd_all_metrics_events') }}
    group by 1, 2, 3, 4
),

base2 as (
    select
        ticket_id,
        metric,
        instance_id,
        apply_sla,
        fulfill,
        breach,
        update_status

    from base
        pivot (min(timestamp) for event_type in ('apply_sla', 'fulfill', 'breach', 'update_status'))
        as p (ticket_id, metric, instance_id, apply_sla, fulfill, breach, update_status)
    order by ticket_id
),

base3 as (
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
    base2 as b
    left join {{ ref('zd_all_metrics_events') }} as me2
        on me2.ticket_id = b.ticket_id
        and me2.metric = b.metric
        and me2.instance_id = b.instance_id
        and me2.event_type in ('apply_sla', 'update_status')
    where b.instance_id != 0 and b.apply_sla is not null
    group by 1, 2, 3, 4, 5, 6, 7
)

select
    a.ticket_id,
    a.metric,
    a.instance_id,
    a.apply_sla as sla_applied_at,
    a.fulfill as sla_fullfilled_at,
    a.breach as sla_breached_at,
    a.update_status as last_status_update_at,
    --a.status,
    --a.sla,
    parse_json(replace(a.sla, 'None', 'null')):policy:title as sla_name,
    parse_json(replace(a.sla, 'None', 'null')):target as sla_target_in_minutes,
    parse_json(replace(a.status, 'None', 'null')):calendar::number as calendar_minutes_used_to_fullfill_sla,
    parse_json(replace(a.status, 'None', 'null')):business::number as business_minutes_used_to_fulfill_sla
from
    base3 as a
