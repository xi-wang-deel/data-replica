-- stg_zendesk_support_deel__sla_policy_metric_history.sql

{{ config(
    materialized = 'table',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with base_sla_policy_metrics as (
    select
        slp.sla_policy_id,
        pm.value:priority::varchar as priority,
        pm.value:metric::varchar as metric,
        pm.value:target::number as target,
        pm.value:business_hours::boolean as business_hours,
        pm.index as index,
        slp.updated_at as sla_policy_updated_at
    from {{ ref('stg_zendesk_support_deel__sla_policy_history') }} as slp,
        lateral flatten(input => slp.policy_metrics) as pm
),

final as (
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
        target as target_in_minutes,
        index,

        -- Booleans
        business_hours as is_business_hours,
        row_number() over (partition by sla_policy_id, priority, metric order by sla_policy_updated_at desc) = 1 as is_latest,

        -- Dates

        -- Timestamps
        sla_policy_updated_at

        -- Semi-structured data

    from base_sla_policy_metrics

    -- qualify included to filter out rows that only have a difference in "updated_at" timestamp,
    -- but none of the other fields change
    qualify row_number() over (partition by unique_key order by sla_policy_updated_at desc) = 1

)

select *
from final
