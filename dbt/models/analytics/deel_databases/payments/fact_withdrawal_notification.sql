{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "payments",
    tags = ["payments", "hourly", "transform"]
) }}

select
    withdrawal_notification_id,
    payment_id,
    provider,
    external_ref,
    notification_type,
    ops_review_status,
    notes,
    data,
    is_known_error,
    completed_at,
    created_at,
    updated_at
from
    {{ active_snapshot('withdrawal_notification_snapshot') }}

