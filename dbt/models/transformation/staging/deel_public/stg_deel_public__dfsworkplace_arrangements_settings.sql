-- stg_deel_public__dfsworkplace_arrangements_settings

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
        id as dfsworkplace_arrangements_settings_id,

        -- IDs
        client_legal_entity_id,
        organization_id,
        eor_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,

        -- Semi-structured data
        allowed_workplace_arrangement_types

    -- Other

    from {{ source('deel_public', 'dfsworkplace_arrangements_settings') }}
    where _fivetran_deleted = false
)

select *
from final
