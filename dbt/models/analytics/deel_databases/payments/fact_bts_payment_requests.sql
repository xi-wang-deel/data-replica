{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "payments",
    tags = ["payments", "hourly", "transform"]
) }}

select
    created_at,
    updated_at,
    request_id as bts_request_id,
    uuid,
    amount,
    currency,
    purpose,
    status
from
    {{ active_snapshot('bts_payment_request_snapshot') }}
