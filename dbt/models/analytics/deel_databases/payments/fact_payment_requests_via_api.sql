{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "payments",
    tags = ["payments", "hourly", "transform"]
) }}

select
    pr.created_at,
    pr.request_id,
    pr.employment_country,
    pr.product,
    bpr.status
from
    {{ active_snapshot('payment_request_snapshot') }} pr
    left join {{ active_snapshot('bts_payment_request_snapshot') }} bpr
        on pr.external_id = bpr.uuid

