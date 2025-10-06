--wework_accesses.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "deel_extra",
    tags = ["hourly"],
    persist_docs = {"relation": true, "columns": true},
    enabled = false
) }}

select
    -- IDs
    wework_id,
    jira_ticket_id,
    contract_id,

    -- Strings
    status,
    jira_ticket_key,
    jira_ticket_type,

    -- Numerics

    -- Booleans

    -- Timestamps
    created_at,
    updated_at,
    cancelled_at,
    cancellation_scheduled_at,
    activated_at

    -- Semi-structured data
from
    {{ ref('stg_deel_public__wework_access') }}
