-- stg_zendesk_support_deel__calls_metrics.sql

{{ config(
    materialized = 'view',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with final as (
    select

        -- IDs
        c.id as call_metric_id,
        c.ticket_id,
        c.agent_id,

        -- Strings
        c.direction,
        c.completion_status,
        c.call_recording_consent,

        -- Numerics
        c.duration,
        c.wait_time,
        c.hold_time,
        c.talk_time,
        c.time_to_answer,
        c.wrap_up_time,
        c.consultation_time,
        c.phone_number,

        -- Booleans

        -- Dates

        -- Timestamps
        c.created_at,
        c.updated_at

        -- Semi-structured data

    from {{ source('zendesk_support', 'call_metric') }} as c
)

select *
from final
