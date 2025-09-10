-- stg_deel_it_public__payment_sessions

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
        created_by,
        updated_at,
        updated_by,
        status,
        session_link,
        expires_at,
        amount_amount,
        amount_currency,
        external_id,
        session_type,
        amount_from_currency,
        amount_exchange_rate,
        sales_order_id,
        deleted_at,
        session_id,
        direct_debit_mandate_id,
        payment_method,
        error_code,
        error_message
    from {{ source('deelit_public_stream', 'payment_sessions') }}
    --Remove deleted rows
    where "_meta/op" != 'd'

)

select *
from final
