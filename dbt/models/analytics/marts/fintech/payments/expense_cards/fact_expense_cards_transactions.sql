-- fact_expense_cards_transactions

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly']
  )
}}


with final as (
    select
        -- IDs
        transaction_id,
        deel_card_tx_id,
        invoice_id,
        legal_entity_id,
        profile_id,
        payout_id,

        -- Strings
        status,
        transaction_type,
        currency,

        -- Numerics
        amount,
        conversion_rate,
        amount_usd,
        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        _fivetran_synced,
        updated_at

    -- Semi-structured data

    -- Other

    from {{ ref('int_expense_cards_transactions') }}
)

select *
from final
