{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["transform"]
) }}

select 
    invoice_id,
    payments_transaction_id
from 
    {{ active_snapshot('invoice_payments_transactions_snapshot') }}
