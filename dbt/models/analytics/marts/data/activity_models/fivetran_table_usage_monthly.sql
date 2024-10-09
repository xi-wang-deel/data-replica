-- fivetran_table_usage_monthly.sql

{{ config(
    materialized = 'table',
    schema = 'data_internal',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['fivetran']
) }}

with final as (
    select
        -- IDs
        unique_key,
        destination_id,
        connector_id,

        -- Strings
        connector_name,
        schema_name,
        table_name,
        connector_type,
        destination_name,

        -- Numerics
        active_rows_free_monthly,
        active_rows_paid_monthly,
        active_rows_total_monthly,

        -- Booleans

        -- Dates
        date_month

        -- Timestamps

        -- Semi-structured data

    from {{ ref('stg_fivetran_deel__mar_table_history') }}
)

select *
from final
