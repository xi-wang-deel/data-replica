-- stg_deel_it_public__store_and_reuse_contract_details

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        -- IDs
        id,
        management_contract_id,

        -- Strings
        country,
        collection_location,
        activation_fee_currency,
        storage_monthly_fee_currency,

        -- Numerics
        activation_fee_amount,
        storage_monthly_fee_amount,

        -- Booleans
        is_main

    from {{ source('deelit_public_stream', 'store_and_reuse_contract_details') }}
    where "_meta/op" != 'd'

)

select *
from final
