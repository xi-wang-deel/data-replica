-- fact_payment_transactions.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "payments",
    tags = ["payments", "hourly", "transform"]
) }}

select
    -- IDs
    payment_transaction_id,

    -- Strings
    provider,
    provider_ref,
    type,
    account,
    currency,
    description,
    data,
    payment_type,
    review_status,

    -- Numerics
    amount,
    fixerio_rate,
    hours_to_first_status_change_by_agent,
    hours_to_completed_by_agent,

    -- Booleans
    is_first_status_change_duration_sla_breached,
    is_completed_duration_sla_breached,
    is_manually_reviewed,
    is_partially_manually_reviewed,
    is_org_to_be_allocated_since_2024,

    -- Dates

    -- Timestamps
    created_at,
    first_status_change_by_agent_timestamp,
    status_changed_by_agent_to_completed_timestamp,
    status_changed_by_agent_to_in_progress_timestamp,
    status_changed_by_agent_to_skipped_timestamp,
    status_changed_by_agent_to_pending_timestamp

    -- Semi-structured data
from
    {{ ref('base_deel_payments__payment_transactions') }}
