-- fact_transactions.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        transaction_id,
        profile_id,
        contract_id,
        invoice_id,
        advance_id,
        item_id,
        deel_card_tx_id as card_transaction_id,
        repayment_id,
        team_id,

        -- Strings
        transaction_type,
        used_psp,
        currency as transaction_currency,
        transaction_country,

        -- Numerics
        abs(amount) as amount_local_currency,
        currency_fx_rate, -- apply conversion directly here
        amount_usd,

        -- Booleans
        pending,

        -- Dates

        -- Timestamps
        completed_at,
        created_at,
        updated_at

        -- Semi-structured data
    from
        {{ ref('int_transactions') }}
)

select *
from final
