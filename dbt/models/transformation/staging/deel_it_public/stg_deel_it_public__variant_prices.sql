-- stg_deel_it_public__variant_prices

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
        variant_id,
        created_at,
        cast(created_at as date) as created_date,
        price_6_months_amount,
        price_6_months_currency,
        price_12_months_amount,
        price_12_months_currency,
        price_24_months_amount,
        price_24_months_currency,
        price_36_months_amount,
        price_36_months_currency,
        price_purchase_amount,
        price_purchase_currency,
        tmp_unbundled_price_6_months_amount,
        tmp_unbundled_price_6_months_currency,
        tmp_unbundled_price_12_months_amount,
        tmp_unbundled_price_12_months_currency,
        tmp_unbundled_price_24_months_amount,
        tmp_unbundled_price_24_months_currency,
        tmp_unbundled_price_36_months_amount,
        tmp_unbundled_price_36_months_currency,
        tmp_unbundled_price_purchase_amount,
        tmp_unbundled_price_purchase_currency,
        coalesce(recommended_retail_price_amount, tmp_unbundled_price_purchase_amount) as recommended_retail_price_amount,
        coalesce(recommended_retail_price_currency, tmp_unbundled_price_purchase_currency) as recommended_retail_price_currency
    from {{ source('deelit_public_stream', 'variant_prices') }}
    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'
)

select *
from final
