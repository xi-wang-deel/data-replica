--fact_revenue_service.sql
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
        -- Timestamps
        finance_recognition_date,
        sales_recognition_date,
        created_at,

        -- IDs
        revenue_entry_id,
        revenue_stream_id,
        organization_id,
        revenue_key,
        contract_id,
        invoice_id,
        team_id,
        profile_id,
        transaction_id,

        -- Strings
        currency,
        recognition_type,

        -- Numerics
        revenue_in_local_currency,
        revenue_in_usd

        -- Booleans

        --JSON
    from {{ ref('stg_deel_revenue__revenue_service_entries') }}
)

select *
from final
