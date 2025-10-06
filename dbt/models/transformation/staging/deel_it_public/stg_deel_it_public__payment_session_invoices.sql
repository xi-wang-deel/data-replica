-- stg_deel_it_public__payment_session_invoices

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
        payment_session_id,
        invoice_id
    from {{ source('deelit_public_stream', 'payment_session_invoices') }}
    --Remove deleted rows
    where "_meta/op" != 'd'

)

select *
from final
