-- stg_api_zendesk_support_deel__all_metric_events

{{ config(
    materialized = 'view',
    schema = 'zendesk_support',
    tags = ['zendesk_support'],
    unique_key = 'metric_event_id',
) }}

with final as (
    select

        -- IDs
        metric_event_id,
        ticket_id,
        instance_id,

        -- Strings
        metric,
        event_type,

        -- Numerics
        row_number() over (partition by ticket_id, metric, instance_id, event_type order by event_time desc) as metric_instance_event_order_desc,

        -- Booleans
        deleted as is_deleted,

        -- Dates

        -- Timestamps
        event_time as event_at,
        lead(event_time) over (partition by ticket_id, metric, instance_id order by event_time) as next_event_at,

        -- Semi-structured data
        status,
        sla
    from {{ ref('zd_all_metrics_events') }}
    -- hotfix for dupes raised here https://letsdeel.slack.com/archives/C06BXR86VJ7/p1752149631296409
    qualify row_number() over (partition by metric_event_id order by event_at desc) = 1
)

select *
from final
