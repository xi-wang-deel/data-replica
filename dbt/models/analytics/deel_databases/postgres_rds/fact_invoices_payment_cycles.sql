-- fact_invoices_payment_cycles.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['hourly', 'transform']
) }}

with final as (
    select
        invoice_id,
        payment_cycle_id
    from {{ ref('stg_deel_public__invoices_payment_cycles') }}
)

select *
from final
