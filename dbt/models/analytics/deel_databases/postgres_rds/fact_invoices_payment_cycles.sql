{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["hourly", "transform"]
) }}

select 
    invoice_id,
    payment_cycle_id
from 
    {{ active_snapshot('invoices_payment_cycles_snapshot') }}
