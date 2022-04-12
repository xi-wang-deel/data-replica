{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["hourly", "transform"]
) }}

select
    hourly_report_id,
    contract_id,
    invoice_id,
    reporter_profile_id,
    reviewer_profile_id,
    remover_profile_id,
    deposit_id,
    payment_cycle_id,
    recurring_report_id,
    reported_at,
    is_confirmed,
    description,
    status,
    bonus_amount,
    amount,
    total,
    filename,
    deel_commission,
    title,
    review_reason,
    reviewed_at,
    type,
    accounting_integrations_data,
    created_at,
    delete_reason
from
    {{ active_snapshot('hourly_report_snapshot') }}
