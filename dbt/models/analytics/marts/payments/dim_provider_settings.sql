-- dim_provider_settings.sql

{{
  config(
    materialized = 'table',
    unique_key = 'provider_settings_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        provider_settings_id,
        provider_settings_uuid,

        -- Strings
        country,
        currency,
        provider,
        type,
        value,
        label,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data
    from {{ ref('stg_deel_payments__provider_settings') }}
)

select *
from final
