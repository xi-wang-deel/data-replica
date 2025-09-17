-- stg_deel_employment__third_party_entity_mappings.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_employment',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as third_party_entity_mapping_id,
        third_party_id,
        legal_entity_id,
        organization_id,

        -- Strings
        legal_entity_name,
        experience_type,

        -- Numerics


        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

    from {{ source('deel_employment_stream', 'third_party_entity_mappings') }}
    where
        "_meta/op" != 'd'
)

select *
from final
