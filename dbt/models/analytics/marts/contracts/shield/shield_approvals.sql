-- shield_approvals.sql
{{
  config(
    materialized = 'table',
    unique_key = 'shield_approval_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_shield',
    tags = ['hourly']
  )
}}


select

        -- IDs
        shield_approval_id,
        contract_id,

        -- Strings
        type,
        contract_name,
        job_title,
        contract_scope,
        notice_period,
        special_clauses,
        additional_documents,
        seniority_level,
        wav_review,

        -- Numerics

        -- Booleans
        is_active,

        -- Timestamps

        created_at,
        updated_at

        -- Semi-structured data

from {{ ref('stg_deel_public__shield_approvals') }}
