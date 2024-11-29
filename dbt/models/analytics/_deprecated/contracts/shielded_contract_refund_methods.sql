{{
  config(
    materialized = 'table',
    unique_key = 'shielded_contract_refund_method_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'shield',
    tags = ['hourly'],
    enabled = false
  )
}}


select

    -- IDs
    shielded_contract_refund_method_id,
    contract_id,
    refund_client_method_id,
    selected_by_profile_id,

    -- Strings

    -- Numerics

    -- Booleans

    -- Dates

    -- Timestamps
    created_at,
    updated_at

    -- Semi-structured data

from {{ ref('stg_deel_public__shielded_contract_refund_methods') }}
