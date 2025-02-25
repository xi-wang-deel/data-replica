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
        _fivetran_deleted,
        is_remote,

        -- Dates

        -- Timestamps
        deleted_at,
        updated_at,
        created_at,
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_ats', 'locations') }}
    where _fivetran_deleted = false
)

select *
from final
