-- stg_deel_public__legal_entity_document_requirement_locations.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'legal_entity_document_requirement_locations_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as legal_entity_document_requirement_locations_id,
        legal_entity_document_requirement_id,
        -- Strings
        country,
        province,
        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        _fivetran_synced
        -- Semi-structured data
    from {{ source('deel_public', 'legal_entity_document_requirement_locations') }}
    where
        _fivetran_deleted = false
)

select *
from final
