-- stg_deel_public_stream__rate_codes.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['daily']
  )
}}

with final as (

    select
        -- IDs
        id as rate_code_id,
        legal_entity_id,
        organization_id,

        -- Strings
        code,
        label,

        -- Numerics
        rate,

        -- Booleans

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_public_stream', 'rate_codes') }}
    where "_meta/op" != 'd'
)

select *
from final
