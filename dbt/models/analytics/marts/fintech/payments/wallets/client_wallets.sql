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
        currency,
        status,
        status_reason,
        status_error_description,
        status_error_description_details,
        -- Booleans
        has_accepted_tnc,
        is_wallet_enabled,
        -- Integers
        -- Timestamps
        tnc_accepted_at,
        created_at

    from {{ ref('int_client_wallets') }}
)

select *
from final
