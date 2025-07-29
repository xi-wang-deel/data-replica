-- stg_deel_it_public__contract_addons

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        id,
        active_on,
        addon_id,
        addon_type,
        is_premium,
        rental_contract_id,
        purchase_contract_id,
        management_contract_id,
        price_amount,
        duration,
        price_currency,
        payment_schema,
        discount / 100 as discount

    from {{ source('deelit_public_stream', 'contract_addons') }}

    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'

)

select *
from final
