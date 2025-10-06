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
        -- IDs
        id,
        active_on,
        addon_id,
        rental_contract_id,
        purchase_contract_id,
        management_contract_id,
        
        -- Strings
        addon_type,
        addon_name,
        addon_items,
        price_currency,
        unit_price_currency,
        payment_schema,
        
        -- Numerics
        price_amount,
        unit_price_amount,
        duration,
        discount / 100 as discount,
        
        -- Booleans
        is_premium,
        
        -- timestapms
        end_on as end_at

    from {{ source('deelit_public_stream', 'contract_addons') }}
    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'

)

select *
from final
