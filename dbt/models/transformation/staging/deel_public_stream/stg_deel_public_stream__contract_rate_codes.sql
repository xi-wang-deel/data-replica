-- stg_deel_public_stream__contract_rate_codes.sql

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
        id as contract_rate_code_id,
        contract_id,
        organization_id,
        rate_code_id,

        -- Strings

        -- Numerics

        -- Booleans
        is_active as is_contract_rate_code_active,
        is_primary as is_contract_rate_code_primary,

        -- Timestamps
        created_at,
        effective_date,
        processed_at,
        updated_at

    from {{ source('deel_public_stream', 'contract_rate_codes') }}
    where "_meta/op" != 'd'
)

select *
from final
