-- stg_zendesk_support_deel__sla_policy_metric_history.sql

{{ config(
    materialized = 'view',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with final as (
    select

        -- IDs
        sla_policy_id,

        -- Strings
        priority,
        metric,

        -- Numerics
        target,

        -- Booleans
        business_hours as is_business_hours,

        -- Dates

        -- Timestamps
        sla_policy_updated_at

        -- Semi-structured data

    from {{ source('zendesk_support', 'sla_policy_metric_history') }}

)

select *
from final
