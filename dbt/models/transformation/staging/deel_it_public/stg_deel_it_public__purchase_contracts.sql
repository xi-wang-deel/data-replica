-- stg_deel_it_public__purchase_contracts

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
        status,
        status_updated_at,
        created_at,
        updated_at,
        updated_by,
        contract_id,
        variant_id,
        organization_id,
        hofy_subsidiary_id,
        billing_entity_id,
        billing_to_address_id,
        shipping_from_address_id,
        pending_on,
        purchased_on,
        cancelled_on,
        base_price_amount,
        base_price_currency,
        unit_price_amount,
        unit_price_currency,
        price_amount,
        price_currency,
        storefront_fee,
        country_multiplier,
        'upfront' as payment_schema

    from {{ source('deelit_public_stream', 'purchase_contracts') }}
    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'
)

select *
from final
