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
        w.wallet_id,
        w.account_id,
        w.provider_account_id,
        w.provider_account_id_old,

        -- Strings
        w.purpose,
        w.currency,
        w.issuer_entity,
        -- Numerics
        w.total_balance,
        w.available_balance,
        -- Booleans
        w.balance_enabled,
        -- Dates

        -- Timestamps
        w.updated_at,
        w.created_at,
        w._fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ ref('stg_deel_wallets__wallets') }} as w
        left join {{ ref('stg_deel_wallets__provider_accounts') }} as pa
            on w.wallet_id = pa.wallet_id
    where pa.provider != 'alviere'
)

select *
from final
