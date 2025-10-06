-- cor_mutual_termination_agreements.sql
{{
  config(
    materialized = 'view',
    unique_key = 'cor_mutual_termination_agreement_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'shield',
    tags = ['daily']
  )
}}


select
    -- IDs
    cor_mutual_termination_agreement_id,
    public_id,
    contract_id,
    proposed_termination_id,
    honoring_notice_period_termination_id,
    document_instance_id,
    submitted_by_profile_id,
    worker_profile_id,
    client_profile_id,


    -- Strings
    status,
    document_file_path,
    worker_signature,
    worker_signature_status,
    client_signature,
    client_signature_status,
    additional_comment,

    -- Dates
    proposed_date,
    honoring_notice_period_date,

    -- Timestamps
    created_at,
    updated_at,
    applied_at

from {{ ref('stg_deel_public__cor_mutual_termination_agreements') }}
