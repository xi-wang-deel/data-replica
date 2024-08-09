--fact_revenue_service_parallel_check.sql
{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'revenue_service',
    tags = ['hourly', 'revenue'],
    enabled = false
  )
}}

with final as (
    select
        -- Dates
        revenue_date,

        -- IDs
        revenue_unique_key,
        revenue_stream_id,
        invoice_id,

        -- Strings
        source,

        -- Numerics
        revenue_fr,
        revenue_rs,
        revenue_delta,
        revenue_estimate,

        -- Booleans
        revenue_match

        --JSON

    from {{ ref('int_revenue_service_parallel_check') }}
)

select *
from final
