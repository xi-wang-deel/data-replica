-- dim_wallets_accounts.sql

{{
  config(
    materialized = 'view',
    unique_key = 'wallet_account_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        wallet_account_id,
        external_id,
        external_id_type,
        external_public_id,

        -- Strings
        kyc_status,
        kyc_level,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _fivetran_synced,
        created_at,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ ref('stg_deel_wallets__accounts') }}
)

select *
from final
