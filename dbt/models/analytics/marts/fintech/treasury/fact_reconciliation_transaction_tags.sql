-- fact_reconciliation_transaction_tags.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['postgres_rds_dimensions', 'hourly', 'transform']
) }}

select
    -- IDs
    tftt.reconciliation_transaction_tag_id,
    tftt.reconciliation_id,
    -- Strings
    tt.name as tag_name,
    tt.comment as tag_comment
    -- Numerics

    -- Booleans

    -- Dates

    -- Timestamps

    -- Semi-structured data

from {{ ref('stg_deel_treasury__reconciliation_transaction_tags') }} as tftt
    inner join {{ ref('stg_deel_treasury__tags') }} as tt
        on tftt.tag_id = tt.tag_id
