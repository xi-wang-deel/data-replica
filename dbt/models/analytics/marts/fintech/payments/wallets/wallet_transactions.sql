-- wallet_transactions

{{
  config(
    materialized = 'table',
    unique_key = 'wallet_transaction_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        transaction_id,
        wallet_id,
        wallet_transaction_id,
        profile_id,
        contract_id,
        -- Strings
        transaction_type,
        currency,
        status,
        -- Numerics
        amount,
        currency_fx_rate,
        amount_usd,
        -- Booleans
        -- Integers
        -- Timestamps
        created_at,
        updated_at

    from {{ ref('int_wallet_transactions') }}
)

select *
from final
