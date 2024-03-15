--fact_work_statements.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["hourly", "transform"]
) }}

select
    -- IDs
    work_statement_id,
    contract_id,
    client_id,
    delegatee_id,
    job_title_id,
    seniority_id,

    -- Strings
    job_title_name,
    status,
    scale,
    scope,
    cycle_scale,
    cycle_end_type,
    payment_due_type,
    client_signature,
    contractor_signature,
    currency,
    attachment,
    custom_name,
    amended_fields,

    -- Numerics
    rate,
    first_cycle_day,
    second_cycle_day,
    cycle_end,
    custom_payment_due_days,
    payment_due_days,
    first_payment,
    termination_notice_days,

    -- Booleans
    is_only_client_reports,
    is_pay_before_weekends,

    -- Dates
    to_be_applied_date,
    first_pay_date,
    effective_date,
    next_or_current_effective_date,
    completion_date,

    -- Timestamps
    client_signed_at,
    invite_sent_at,
    contractor_signed_at,
    signed_at,
    created_at,
    to_be_applied_at,
    updated_at,
    deleted_at

from
    {{ ref('int_work_statements') }}
