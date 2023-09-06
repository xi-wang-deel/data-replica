-- fact_invoice_sanity_checks.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['hourly', 'transform']
) }}

with final as (
    select
        -- IDs
        sanity_check_id,

        -- Strings
        subset,

        -- Numerics
        found_invoice_count,
        compared_invoice_count,
        mismatch_count,

        -- Booleans
        -- Dates

        -- Timestamps
        ran_at,
        created_at_from,
        created_at_to

        -- Semi-structured data
    from {{ ref('stg_deel_public__invoice_sanity_checks') }}
)

select *
from final