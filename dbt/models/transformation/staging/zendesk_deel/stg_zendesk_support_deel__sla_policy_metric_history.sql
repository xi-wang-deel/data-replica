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
        {{ dbt_utils.generate_surrogate_key(
            ['sla_policy_id',
            'priority',
            'metric',
            'target',
            'business_hours',
            'index']
        ) }} as unique_key,

        -- Strings
        priority,
        metric,

        -- Numerics
        target,
        index,

        -- Booleans
        business_hours as is_business_hours,

        -- Dates

        -- Timestamps
        sla_policy_updated_at

        -- Semi-structured data

    from {{ source('zendesk_support', 'sla_policy_metric_history') }}

    -- qualify included to filter out rows that only have a difference in "updated_at" timestamp,
    -- but none of the other fields change
    qualify row_number() over (partition by unique_key order by sla_policy_updated_at desc) = 1

)

select *
from final
