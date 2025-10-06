-- stg_deel_public__worker_document_requirement_locations

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        id as worker_document_requirement_location_id,
        worker_document_requirement_id,
        _fivetran_id,

        -- Strings
        country,

        -- Numerics

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        _fivetran_synced,

        -- Semi-structured data
        provinces

        -- Other

    from {{ source('deel_public', 'worker_document_requirement_locations') }}
    where _fivetran_deleted = false
)

select *
from final
