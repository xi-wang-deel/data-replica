{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_public',
    tags = ['deel_public','hourly']
  )
}}


select

    -- IDs
    servicereports_id,
    profile_id,
    period_id,
    equipment_id,
    contract_id,
    organization_id,
    invoice_id,
    team_id,
    dpa_agreement_id,
    guarantee_id,
    hofy_equipment_id,
    wework_access_id,
    hris_monthly_snapshot_id,
    public_id,

    -- Strings
    description,
    type,
    status,

    -- Numerics
    amount,
    count,

    -- Timestamps
    created_at,
    deleted_at

    -- Semi-structured data

from {{ ref('stg_deel_public__service_reports') }}
