--dim_coworking_accesses.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_extra',
    tags = ['hourly'],
    persist_docs = {'relation': true, 'columns': true}
) }}

select
    -- IDs
    coworking_accesses_id,
    jira_ticket_id,
    contract_id,
    public_id,
    coworking_id,
    jira_ticket_key,

    -- Strings
    vendor_type,
    jira_ticket_type,
    status,

    -- Booleans

    -- Timestamps
    created_at,
    updated_at,
    cancelled_at,
    activated_at,
    cancellation_scheduled_at
from
    {{ ref('stg_deel_public__coworking_accesses') }}
