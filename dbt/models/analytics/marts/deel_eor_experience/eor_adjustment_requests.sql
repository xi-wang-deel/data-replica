{{
  config(
    materialized = 'table',
    unique_key = 'adjustment_request_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

select
    -- IDs
    adjustment_request_id,
    eor_contract_id,
    hourly_report_id,
    adjuster_profile_id,
    reviewer_profile_id,
    payroll_verification_detail_id,
    expensify_id,
    s3_file_id,
    payroll_report_column_id,
    payroll_event_id,
    recurring_adjustment_request_id,
    fixed_adjustment_id,
    adjustment_category_id,

    -- Strings
    original_currency,
    original_value,
    description,
    adjuster_type,
    status,
    payroll_event_reference,
    title,
    payroll_verification_status,
    decline_reason,
    adjustment_category_name,
    adjustment_category_group_name,
    payroll_report_column_system_name,
    escalation_reason,
    escalation_description,
    verified_by,

    -- Numerics
    amount,

    -- Booleans
    is_recurring,
    -- Dates

    -- Timestamps
    reviewed_at,
    created_at,
    updated_at,
    verified_at

    -- Semi-structured data

from {{ ref('int_eor_adjustment_requests') }}