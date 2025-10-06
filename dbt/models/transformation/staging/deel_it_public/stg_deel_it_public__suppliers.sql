-- stg_deel_it_public__suppliers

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
        created_at,
        type as supplier_type,
        name,
        legal_name,
        payment_term,
        primary_currency,
        allowed_currencies,
        credit_limit_amount,
        unlimited_credit,
        hofy_subsidiary_id,
        countries,
        billing_address_id,
        shipping_address_id
    from {{ source('deelit_public_stream', 'suppliers') }}
    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'

)

select *
from final
