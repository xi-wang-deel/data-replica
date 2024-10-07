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
        wallet_transaction_id,
        wallet_id,
        transaction_id,
        -- Strings
        provider_ref,
        status,
        transaction_type,
        -- Booleans
        -- Integers
        -- Timestamps
        created_at,
        updated_at

    from {{ ref('stg_deel_public__wallet_transactions') }}
)

select *
from final
