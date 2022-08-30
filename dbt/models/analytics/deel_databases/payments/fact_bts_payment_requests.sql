{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "payments",
    tags = ["payments", "hourly", "transform"]
) }}

select
    request_id as bts_request_id,
    uuid,
    created_at as bts_request_created_at,
    updated_at as bts_request_updated_at,
    amount as bts_amount,
    currency as bts_currency,
    purpose as bts_purpose,
    status as bts_status
from
    {{ active_snapshot('bts_payment_request_snapshot') }}
