{{
  config(
    materialized = 'table',
    unique_key = 'shield_deposit_refund_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'shield',
    tags = ['hourly'],
    enabled = false
  )
}}


select

    -- IDs
    shield_deposit_refund_id,
    contract_id,
    client_method_id,

    -- Strings
    currency,

    -- Numerics
    total,

    -- Booleans
    refunded_off_platform,

    -- Dates

    -- Timestamps
    paid_at,
    created_at,
    updated_at

    -- Semi-structured data

from {{ ref('stg_deel_public__shield_deposit_refunds') }}
