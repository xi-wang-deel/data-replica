-- fact_wallets_transactions.sql

{{
  config(
    materialized = 'view',
    unique_key = 'transaction_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly']
  )
}}

with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
),

new_transactions as (
    select
        -- Primary Key
        -- IDs
        null as transaction_id,
        t.wallet_id,
        t.transaction_id as wallet_transaction_id,
        null as profile_id,
        null as contract_id,
        t.transaction_type,
        t.transaction_reference,
        t.idempotency_key,
        t.provider_reference,
        t.tx_type,
        -- Strings
        t.currency,
        t.state as status,
        -- Numerics
        t.amount,
        iff(t.currency in ('USD', 'USDC'), 1, fx.fx_rate)::numeric(38, 8) as currency_fx_rate,
        round(t.amount / currency_fx_rate, 2) as amount_usd,
        -- Booleans
        true as is_new_schema,
        -- Dates
        -- Timestamps
        t.created_at,
        t.updated_at
    from {{ ref('stg_deel_wallets__transactions') }} as t
        left join {{ ref('stg_deel_wallets__provider_accounts') }} as pa
            on t.wallet_id = pa.wallet_id
        left join {{ ref('stg_deel_wallets__wallets') }} as w
            on t.wallet_id = w.wallet_id
        left join {{ ref('stg_deel_wallets__accounts') }} as a
            on w.account_id = a.wallet_account_id
        left join conversion as fx
            on
                t.currency = fx.to_currency
                and t.created_at::date = fx.conversion_date
    where pa.provider != 'alviere'
),



old_transactions as (
    select
        -- IDs
        transaction_id,
        wallet_id,
        wallet_transaction_id,
        profile_id,
        contract_id,
        -- Strings
        transaction_type,
        null as transaction_reference,
        null as idempotency_key,
        null as provider_reference,
        null as tx_type,
        currency,
        status,
        -- Numerics
        amount,
        currency_fx_rate,
        amount_usd,
        -- Booleans
        false as is_new_schema,
        -- Integers
        -- Timestamps
        created_at,
        updated_at
    from {{ ref('int_wallet_transactions') }}
),

unioned as (
    select *
    from new_transactions

    union all

    select *
    from old_transactions
)

select
    {{ dbt_utils.generate_surrogate_key(['transaction_id', 'wallet_transaction_id']) }} as unique_key,
    *
from unioned
