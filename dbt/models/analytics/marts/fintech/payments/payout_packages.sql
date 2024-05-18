-- payout_packages.sql

{{
  config(
    materialized = 'table',
    unique_key = 'payout_package_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['daily']
  )
}}

select
    -- IDs
    payout_package_id,
    reference,

    -- Strings
    package_name,

    -- Numerics

    -- Booleans
    is_ocp,

    -- Dates

    -- Timestamps
    created_at,
    updated_at

    -- Semi-structured data

from {{ ref('stg_deel_payments_admin__payout_packages') }}
