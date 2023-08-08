-- fact_invoice_payments_transactions.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['hourly', 'transform']
) }}

with final as (
    select
        invoice_id,
        payments_transaction_id
    from {{ ref('stg_deel_public__invoice_payments_transactions') }}
)

select *
from final
