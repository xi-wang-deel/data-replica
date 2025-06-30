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

with final as (
    select
        -- Primary Key

        -- IDs
        transaction_id,
        operation_id,
        wallet_id,
        transaction_group_id,

        -- Strings
        transaction_type,
        operation_key,
        state,
        currency,

        -- Numerics
        amount,

        -- Booleans

        -- Dates

        -- Timestamps
        _fivetran_synced,
        created_at,
        updated_at,

        -- Semi-structured data
        metadata

        -- Other

    from {{ ref('stg_deel_wallets__transactions') }}
)

select *
from final
