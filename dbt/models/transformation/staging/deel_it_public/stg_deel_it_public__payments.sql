-- stg_deel_it_public__payments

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
        payment_session_id,
        transaction_on,
        hofy_subsidiary_id,
        billing_entity_id,
        provider
    from {{ source('deelit_public_stream', 'payments') }}
    --Remove deleted rows
    where "_meta/op" != 'd'

)

select *
from final
