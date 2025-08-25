-- stg_deel_ats__locations

{{
  config(
    materialized = 'view',
    schema = 'deel_ats',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as locations_id,

        -- IDs
        organization_id,
        location_group_id,

        -- Strings
        province_or_region_text,
        name,
        city,
        country_code,

        -- Numerics

        -- Booleans
        "_meta/op" = 'd' as _fivetran_deleted,
        is_remote,

        -- Dates

        -- Timestamps
        deleted_at::timestamp_tz as deleted_at,
        updated_at::timestamp_tz as updated_at,
        created_at::timestamp_tz as created_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_ats_stream', 'locations') }}
    where "_meta/op" != 'd'
)

select *
from final
