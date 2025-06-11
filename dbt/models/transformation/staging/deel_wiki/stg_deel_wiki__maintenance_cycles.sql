-- stg_deel_wiki__maintenance_cycles.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_wiki',
    unique_key = 'maintenance_cycle_id',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id as maintenance_cycle_id,
        pageid as page_id,
        statusbyuser as status_updated_by_user_id,

        -- Numerics
        cycleinterval as cycle_interval_months,

        -- Strings
        status as cycle_status,

        -- Booleans
        is_individual as is_individual_maintenance_cycle,

        -- Dates
        lastcycledate as last_cycle_date,
        lastverifieddate as last_verified_date,

        -- Timestamps
        createdat::timestamp_tz as cycle_created_at,
        updatedat::timestamp_tz as cycle_updated_at,
        flow_published_at::timestamp_tz as _fivetran_synced, -- To be removed: This key was kept for downstream backward compatibility
        flow_published_at::timestamp_tz as _record_synced_at

    from {{ source('wikijs_deel_stream', 'maintenance_cycles') }}
    where "_meta/op" != 'd'
)

select *
from final
