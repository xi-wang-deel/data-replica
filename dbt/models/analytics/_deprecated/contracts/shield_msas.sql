{{
  config(
    materialized = 'table',
    unique_key = 'contract_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'shield',
    tags = ['hourly'],
    enabled = false
  )
}}


select
        contract_id,
        shield_sow_id,
        shield_msa_datum_id,
        document_file_id,
        remover_user_id,
        client_legal_entity_id,
        team_id,
        organization_id,
        owner_id,


        -- Strings
        platform_fee_type,
        deleted_reason,
        deposit_fee_type,
        renewal_term,
        interest_rate_calculation_type,
        initial_term,
        admin_dash_link,
        contract_oid,
        name,
        state,
        description,
        special_clause,
        attachment,

        -- Numerics
        interest_rate,
        consulting_fee,
        deposit_fee,
        platform_fee,
        additional_fee,
        setup_fee,

        -- Booleans

        -- Dates

        -- Timestamps
        next_renewal_at,
        sow_created_at,
        sow_effective_at,
        completed_at,
        completion_date,
        client_signed_at,
        effective_date,
        status,
        created_at

        -- Semi-structured data
from {{ ref('int_shield_msa') }}
