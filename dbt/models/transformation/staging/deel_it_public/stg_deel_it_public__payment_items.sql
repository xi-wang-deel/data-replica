-- stg_deel_it_public__payment_items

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
        payment_id,
        invoice_id
    from {{ source('deelit_public_stream', 'payment_items') }}
    --Remove deleted rows
    where "_meta/op" != 'd'

)

select *
from final
