{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["transform"]
)}}

select
    withdrawal_id,
    automation_rule_id,
    transaction_id,
    external_transaction_id,
    status,
    reference,
    payment_method,
    payload,
    rates,
    withdrawal_method,
    settlement_amount,
    paid_at,
    revenue,
    used_psp,
    settlement_currency,
    purpose,
    approval_required_reason,
    client_method,
    created_at,
    updated_at
from 
    {{ active_snapshot('withdrawal_snapshot') }}
