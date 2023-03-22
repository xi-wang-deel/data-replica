{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["hourly", "transform"]
) }}

select

    -- IDs
    nda_id,
    contract_id,


    -- Strings
    status,
    client_signature,
    contractor_signature,
    document_key,
    document_filename,
    rejection_reason,

    -- Numerics

    -- Booleans
    is_custom,

    -- Dates

    -- Timestamps
    client_signed_at,
    contractor_signed_at,
    last_reminded_to_sign_at,
    rejected_at,
    created_at,
    updated_at

    -- Semi-structured data

from {{ ref('stg_deel_public__ndas') }}
