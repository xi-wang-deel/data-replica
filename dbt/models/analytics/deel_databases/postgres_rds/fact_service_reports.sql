{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["hourly", "transform"]
) }}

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

    -- Strings
    description,
    type,
    status,

    -- Numerics
    amount,
    count,


    -- Booleans

    -- Dates

    -- Timestamps
    created_at,
    deleted_at

    -- Semi-structured data

from
     {{ active_snapshot('servicereports_snapshot') }}
