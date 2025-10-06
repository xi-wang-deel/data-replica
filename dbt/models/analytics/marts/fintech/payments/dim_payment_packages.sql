-- dim_payment_packages.sql

{{
  config(
    materialized = 'view',
    unique_key = 'payout_package_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['daily']
  )
}}

select
    -- IDs
    payment_package_id as payout_package_id,
    client_ref as reference,

    -- Strings
    name as package_name,

    -- Numerics

    -- Booleans
    automated_flow as is_ocp,

    -- Dates

    -- Timestamps
    created_at,
    updated_at

    -- Semi-structured data

from {{ ref('stg_deel_payments__payment_packages') }}
