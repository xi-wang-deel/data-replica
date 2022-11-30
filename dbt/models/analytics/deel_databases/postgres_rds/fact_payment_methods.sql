{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["hourly", "transform"]
) }}

select
    method_id,
    profile_id,
    organization_id,
    verify_attempts,
    payment_method,
    is_active,
    is_default,
    is_cross_border,
    payload,
    payload['status']::varchar as verification_status,
    refreshed_at,
    created_at,
    updated_at
from
    {{ active_snapshot('deel_payment_methods_snapshot') }}
