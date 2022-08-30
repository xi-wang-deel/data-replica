{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "payments",
    tags = ["payments", "hourly", "transform"]
) }}

select
    created_at as request_created_at,
    updated_at as request_updated_at,
    request_id,
    external_id,
    amount,
    employment_country,
    product,
    status
from
    {{ active_snapshot('payment_request_snapshot') }}
