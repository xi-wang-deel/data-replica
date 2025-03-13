-- stg_deel_expense_cards__expense_events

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
        cards_tx_id,
        id as expense_event_id,
        provider_tx_id,
        network_transaction_id,
        parent_id,
        adjustment_id,
        event_id,
        employee_id,

        -- Strings
        mcc as merchant_category_code,
        account_currency,
        event_type,
        transaction_currency,
        merchant_name,
        merchant_country,
        merchant_city,

        -- Numerics
        transaction_amount,
        account_amount,

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at,
        created_at,
        _fivetran_synced,

        -- Semi-structured data
        event

        -- Other

    from {{ source('cards_expense_cards', 'expense_events') }}
    where _fivetran_deleted = false
)

select *
from final
