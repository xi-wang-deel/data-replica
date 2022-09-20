{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}

select
    profile_event_id,
    profile_id,
    actor_id,
    actor_type,
    type,
    payload,
    payload['previous']::varchar as previous_event_value,
    payload['present']::varchar as new_event_value,
    payload['paymentsTransactionId']::int as payment_transaction_id,
    created_at,
    updated_at
from {{ active_snapshot('profile_events_snapshot') }}
