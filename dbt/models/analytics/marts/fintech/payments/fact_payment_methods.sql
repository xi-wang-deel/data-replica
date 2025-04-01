-- fact_payment_methods.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly', 'transform']
) }}

with final as (
    select
        -- IDs
        method_id,
        profile_id,
        organization_id,

        -- Strings
        payment_method,
        payment_method_type,
        verification_status,
        issuer_country_code,
        card_brand,
        card_funding_type,
        issuer_currency,
        -- Numerics
        verify_attempts,

        -- Booleans
        is_active,
        is_default,
        is_cross_border,

        -- Dates

        -- Timestamps
        refreshed_at,
        created_at,
        updated_at

        -- Semi-structured data
    from {{ ref('stg_deel_public__payment_methods') }}
)

select *
from final
