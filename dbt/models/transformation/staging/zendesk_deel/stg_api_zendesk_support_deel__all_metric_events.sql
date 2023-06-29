-- stg_api_zendesk_support_deel__all_metric_events.sql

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

        -- Booleans
        deleted as is_deleted,

        -- Dates

        -- Timestamps
        event_time,

        -- Semi-structured data
        status,
        sla
    from {{ ref('zd_all_metrics_events') }}
)

select *
from final
