-- fact_hourly_report.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "core",
    tags = ["hourly", "transform"]
) }}

select
    -- IDs
    hourly_report_id,
    contract_id,
    invoice_id,
    shield_source_invoice_id,
    shield_source_contract_id,
    reporter_profile_id,
    reviewer_profile_id,
    remover_profile_id,
    deposit_id,
    payment_cycle_id,
    recurring_report_id,
    invoice_report_category_id,
    service_report_id,
    ic_mass_csv_upload_id,

    -- Strings
    description,
    status,
    currency,
    filename,
    title,
    review_reason,
    type,
    delete_reason,
    ic_hourly_report_source_type,
    reporter_type,

    -- Numerics
    bonus_amount,
    amount,
    total,
    deel_commission,
    total_usd,
    shield_au_prt_amount,
    shield_au_super_amount,

    -- Booleans
    is_confirmed,
    was_amount_edited,
    is_custom_category,
    is_ic_auto_approved,

    -- Dates
    -- Timestamps
    reported_at,
    reviewed_at,
    created_at,
    deleted_at,
    eor_mid_month

    -- Semi-structured data
from
    {{ ref('int_hourly_report') }}
