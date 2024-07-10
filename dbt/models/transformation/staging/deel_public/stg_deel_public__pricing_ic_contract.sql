-- stg_deel_public__pricing_ic_contract.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'pricing_ic_contract_id',
    tags = ['hourly']
  )
}}

with final as (
    select

        -- IDs
        id as pricing_ic_contract_id,
        pricing_id,

        -- Strings
        fee_calculation_method,

        -- Numerics
        maximum_fee_limit,

        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_public', 'pricing_ic_contract') }}
    where _fivetran_deleted = false
)

select *
from final
