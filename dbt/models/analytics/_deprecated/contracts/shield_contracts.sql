--shield_contracts.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'shield',
    tags = ['hourly'],
    enabled = false
  )
}}


select
    -- IDs
    contract_id,
    shield_agreement_datum_id,

    -- Strings
    latest_contractor_signature,
    latest_deel_signature,
    latest_client_signature,

    -- Numerics
    hours_deel_signs_after_last_party,
    ct_work_statements,

    --Booleans
    is_shield_deposit_required_before_sign,
    is_deposit_required,

    -- Timestamps
    latest_contractor_signed_at,
    latest_deel_signed_at,
    latest_client_signed_at,
    updated_at,
    created_at,
    deleted_at,
    activated_at,
    ended_at

    -- Semi-structured data

from {{ ref('int_shield_contracts') }}
