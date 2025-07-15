-- stg_deel_cdd__transitioning_legal_entities

{{
  config(
    materialized = 'view',
    schema = 'deel_cdd',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id as transitioning_legal_entity_id,
        -- IDs
        legal_entity_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at,
        created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_cdd', 'transitioning_legal_entities') }}
    where _fivetran_deleted = false
)

select *
from final
