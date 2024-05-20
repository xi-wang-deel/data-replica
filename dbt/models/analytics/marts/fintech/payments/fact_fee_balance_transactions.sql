-- fact_fee_balance_transactions.sql

{{
  config(
    materialized = 'table',
    unique_key = 'fee_balance_transaction_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        fee_balance_transaction_id,
        invoice_id,
        organization_id,

        -- Strings
        type,

        -- Numerics

        -- Booleans
        amount,

        -- Timestamps
        created_at,
        updated_at,
        canceled_at

        -- Semi-structured data
    from {{ ref('stg_deel_public__fee_balance_transactions') }}
)

select *
from final
