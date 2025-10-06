-- stg_deel_public_stream__transaction_live

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['ddd_source']
  )
}}

with final as (
    select
        -- Primary Key
        id as transaction_id,

        -- IDs
        original_transaction_id,
        public_id,
        contract_id,
        client_balance_transaction_id,
        deel_card_tx_id,
        item_id,
        advance_id,
        repayment_id,
        user_id,

        -- Strings
        currency,
        transaction_type,
        "_meta/op",

        -- Numerics
        amount,

        -- Booleans
        pending,

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other
        deleted_at,
        completed_at,
        updated_at,
        created_at,
        flow_published_at

    from {{ source('deel_public_stream', 'transaction_live') }}
    where "_meta/op" != 'd'
)

select *
from final
