-- stg_deel_public__document_templates_locations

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
        id as document_template_location_id,

        -- IDs
        document_template_id,

        -- Strings
        country,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _fivetran_synced,

        -- Semi-structured data
        provinces

        -- Other

    from {{ source('deel_public', 'document_templates_locations') }}
    where _fivetran_deleted = false
)

select *
from final
