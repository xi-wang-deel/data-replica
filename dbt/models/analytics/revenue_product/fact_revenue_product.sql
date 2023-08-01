-- fact_revenue_product.sql
{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'revenue_product',
    tags = ['hourly', 'revenue']
  )
}}

with final as (
    select
        -- Timestamps
        finance_recognition_date,
        sales_recognition_date,
        created_at,

        -- IDs
        revenue_entry_id,
        revenue_stream_id,
        organization_id,
        revenue_key,

        -- Strings
        currency,
        recognition_type,

        -- Numerics
        revenue_in_local_currency,
        revenue_in_usd

        -- Booleans

        --JSON
    from {{ ref('stg_deel_revenue__revenue_entries') }}
)

select *
from final
