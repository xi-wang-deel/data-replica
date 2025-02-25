-- stg_deel_ats__job_locations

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
        id as job_locations_id,

        -- IDs
        organization_id,
        location_id,
        job_id,

        -- Strings

        -- Numerics

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        updated_at,
        _fivetran_synced,
        created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_ats', 'job_locations') }}
    where _fivetran_deleted = false
)

select *
from final
