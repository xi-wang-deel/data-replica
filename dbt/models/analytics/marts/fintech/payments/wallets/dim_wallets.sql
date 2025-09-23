-- dim_wallets.sql

{{
  config(
    materialized = 'view',
    unique_key = 'wallet_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        wallet_id,
        account_id,
        provider_account_id,
        provider_account_id_old,

        -- Strings
        purpose,
        currency,

        -- Numerics
        total_balance,
        available_balance,
        -- Booleans
        balance_enabled,
        -- Dates

        -- Timestamps
        updated_at,
        created_at,
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ ref('stg_deel_wallets__wallets') }}
)

select *
from final
