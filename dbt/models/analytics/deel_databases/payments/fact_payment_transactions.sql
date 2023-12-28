-- fact_payment_transactions.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "payments",
    tags = ["payments", "hourly", "transform"]
) }}

select
    payment_transaction_id,
    provider,
    provider_ref,
    type,
    account,
    amount,
    currency,
    description,
    data,
    created_at,
    fixerio_rate,
    payment_type,
    review_status,
    first_status_change_by_agent_timestamp,
    status_changed_by_agent_to_completed_timestamp,
    status_changed_by_agent_to_in_progress_timestamp,
    status_changed_by_agent_to_skipped_timestamp,
    status_changed_by_agent_to_pending_timestamp,
    hours_to_first_status_change_by_agent,
    is_first_status_change_duration_sla_breached,
    hours_to_completed_by_agent,
    is_completed_duration_sla_breached
from
    {{ ref('base_deel_payments__payment_transactions') }}

