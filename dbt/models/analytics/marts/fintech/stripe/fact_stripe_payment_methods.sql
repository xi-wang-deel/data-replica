-- fact_stripe_payment_methods.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['bi_daily']
) }}

select
    -- IDs
    stripe_payment_method_id,
    stripe_customer_id,

    -- Strings
    billing_detail_address_city,
    billing_detail_address_country,
    billing_detail_address_line_1,
    billing_detail_address_line_2,
    billing_detail_address_postal_code,
    billing_detail_address_state,
    billing_detail_email,
    billing_detail_name,
    billing_detail_phone,
    type,

    -- Numerics

    -- Booleans
    is_livemode,

    -- Dates

    -- Timestamps
    created_at

    -- Semi-structured data
from {{ ref('stg_stripe_deel__payment_methods') }}
