-- client_wallets.sql

{{
  config(
    materialized = 'table',
    unique_key = 'legal_entity_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        provider_wallet_id,
        legal_entity_id,
        -- Strings
        provider,
        status_or_stage,
        -- Booleans
        has_accepted_tnc,
        -- Integers
        -- Timestamps
        terms_and_condition_accepted_at,
        wallet_created_at

    from {{ ref('int_client_wallets') }}
)

select *
from final
