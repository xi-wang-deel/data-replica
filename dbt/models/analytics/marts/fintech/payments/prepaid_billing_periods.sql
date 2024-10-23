-- prepaid_billing_periods.sql

{{
  config(
    materialized = 'table',
    unique_key = 'prepaid_billing_period_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        prepaid_billing_period_id,
        prepaid_billing_client_contract_id,
        invoice_id,

        -- Dates
        start_date,
        end_date,
        invoice_issue_date,

        -- Timestamps
        created_at,
        updated_at,
        funded_at

        -- Semi structured data
    from {{ ref('stg_deel_public__prepaid_billing_periods') }}
)

select *
from final
