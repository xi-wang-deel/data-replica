-- stg_deel_hr__usage.sql

{{ config(
    materialized = 'view',
    schema = 'deel_hr',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as snapshot_id,
        organization_id,

        -- Numerics
        offboarding_count,
        hiring_count,
        onboarding_count,
        active_count,

        -- Dates
        snapshot_date,

        -- Semi-structured data
        user_ids

    from {{ source('deel_public', 'hris_usage_snapshots') }}
)

select *
from final
