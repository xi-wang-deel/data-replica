-- stg_deel_hr__usage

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

    from {{ source('deel_public_stream', 'hris_usage_snapshots') }}
    -- removing duplicate rows (about 1400), keeping the most recent one
    qualify row_number() over (partition by organization_id, snapshot_date order by snapshot_date desc) = 1
)

select *
from final
