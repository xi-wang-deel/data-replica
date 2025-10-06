-- stg_deel_expense_cards__transactions

{{
  config(
    materialized = 'view',
    schema = 'deel_expense_cards',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        id as transaction_id,
        deel_card_tx_id,
        invoice_id,
        legal_entity_id,
        employee_id,
        payout_id,

        -- Strings
        status,
        transaction_type,
        currency,

        -- Numerics
        amount,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        _fivetran_synced,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('cards_expense_cards', 'transactions') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
