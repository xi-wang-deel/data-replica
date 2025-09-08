-- stg_deel_peo__peo_work_locations.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as peo_work_location_id,
        client_id,
        prism_client_work_location_id,
        deel_entity_work_location_id,
        organization_id,
        -- Strings
        sync_operation,
        state,
        zip,
        city,
        street,
        -- Numerics
        -- Booleans
        -- Dates
        sync_date::timestamp_tz as sync_date,
        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

    from {{ source('deel_peo_stream', 'peo_work_locations') }}
    where "_meta/op" != 'd'
)

select *
from final
