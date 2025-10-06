-- stg_deel_public__fee_balance_transactions.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'fee_balance_transaction_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as fee_balance_transaction_id,
        invoice_id,
        organization_id,
        legal_entity_id,

        -- Strings
        type,
        product_type,

        -- Numerics
        amount::number(10, 2) as amount,

        -- Booleans


        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        canceled_at::timestamp_tz as canceled_at

        -- Semi-structured data
    from {{ source('deel_public_stream', 'fee_balance_transactions') }}
    where "_meta/op" != 'd'
)

select *
from final
