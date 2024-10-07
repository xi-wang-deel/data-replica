-- wallets

{{
  config(
    materialized = 'table',
    unique_key = 'wallet_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        wallet_id,
        profile_id,
        account_id,
        -- Strings
        status,
        provider_ref,
        provider,
        -- Booleans
        has_accepted_tnc,
        -- Integers
        -- Timestamps
        created_at,
        tnc_accepted_at,
        updated_at

    from {{ ref('stg_deel_public__wallets') }}
)

select *
from final
