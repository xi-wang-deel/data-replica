--stg_deel_revenue__revenues_manual_shift
{{
  config(
    materialized = 'view',
    schema = 'deel_revenue',
    tags = ['hourly', 'revenue'],
    enabled = false
  )
}}

with final as (
    select
        -- IDs
        invoice_id,
        revenue_stream_id_ as revenue_stream_id,

        -- Strings
        jira_ticket_ as jira_ticket,

        -- Numerics
        amount_usd,

        -- Booleans

        -- Timestamps

        -- Dates
        actual_revenue_date,
        shifted_revenue_date

        --JSON

    from {{ source('google_sheets_inhouse_ingestion', 'manual_revenue_shift') }}
)

select *
from final
