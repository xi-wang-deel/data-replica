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
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,

        -- Semi-structured data
        {{ fivetran_estuary_variant_mapping('allowed_workplace_arrangement_types') }} as allowed_workplace_arrangement_types

    -- Other

    from {{ source('deel_public_stream', 'dfsworkplace_arrangements_settings') }}
    where "_meta/op" != 'd'
)

select *
from final
