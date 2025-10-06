-- dim_wallets_provider_accounts.sql

{{
  config(
    materialized = 'view',
    unique_key = 'wallet_provider_account_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        wallet_provider_account_id,
        provider,
        provider_reference,
        provider_beneficiary,
        wallet_id,

        -- Strings
        currency,
        status,
        storage_type,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at,
        _fivetran_synced,
        created_at

        -- Semi-structured data

        -- Other

    from {{ ref('stg_deel_wallets__provider_accounts') }}
)

select *
from final
