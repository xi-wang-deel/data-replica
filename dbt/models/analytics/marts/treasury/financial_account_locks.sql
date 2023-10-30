-- financial_account_locks.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['daily'],
    persist_docs = {'relation': true, 'columns': true}
) }}

select
    -- IDs
    financial_account_id,
    -- Strings
    -- Numerics
    -- Booleans
    is_locked,
    -- Dates
    cycle as month
-- Timestamps
-- semi-structured data
from {{ ref('stg_financial_account_locks') }}
