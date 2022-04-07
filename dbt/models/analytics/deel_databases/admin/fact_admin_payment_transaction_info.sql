{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "admin",
    tags = ["admin", "hourly", "transform"]
) }}

select
    payments_transaction_id,
    payment_type,
    review_status
from
    {{ active_snapshot('admin_payments_transaction_info_snapshot') }}
