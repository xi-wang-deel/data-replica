--int_zendesk_support_deel__slas.sql

{{ config(
    materialized = 'table',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with final as (

    select

    -- IDs
        ticket_id,
        instance_id,

        -- Strings
        metric,
        sla_name,

        -- Numerics
        sla_target_in_minutes,
        calendar_minutes_used_to_fullfill_sla,
        business_minutes_used_to_fulfill_sla,

        -- Booleans


        -- Dates


        -- Timestamps
        sla_applied_at,
        sla_fullfilled_at,
        sla_breached_at,
        last_status_update_at

    -- Semi-structured data


    from
        {{ ref('base_zendesk_support_deel__slas') }}
)

select *
from
    final
