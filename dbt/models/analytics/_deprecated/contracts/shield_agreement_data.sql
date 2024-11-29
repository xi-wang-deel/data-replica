-- shield_agreement_data.sql
{{
  config(
    materialized = 'table',
    unique_key = 'shield_agreement_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'shield',
    tags = ['hourly'],
    enabled = false
  )
}}


select

    -- IDs
    shield_agreement_id,
    msa_contract_id,
    provider_legal_entity_id,
    provider_organization_id,
    client_legal_entity_id,
    client_organization_id,
    agreement_id,
    provider_id,

    -- Strings

    -- Numerics
    shielded_min_termination_notice_days,

    -- Booleans
    is_auto_sign_contracts_by_provider,
    is_signed_off_platform,

    -- Timestamps
    last_client_invitation_sent_at,
    created_at,
    updated_at

    -- Semi-structured dat

from {{ ref('stg_deel_public__shield_agreements') }}
