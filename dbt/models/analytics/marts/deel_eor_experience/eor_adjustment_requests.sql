{{
  config(
    materialized = 'table',
    unique_key = 'adjustment_request_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

with forex as (

  select

    conversion_date,
    from_currency,
    to_currency,
    fx_rate

  from {{ ref('int_forex') }}

)

select
    -- IDs
    ieor.adjustment_request_id,
    ieor.eor_contract_id,
    ieor.hourly_report_id,
    ieor.adjuster_profile_id,
    ieor.reviewer_profile_id,
    ieor.payroll_verification_detail_id,
    ieor.expensify_id,
    ieor.s3_file_id,
    ieor.payroll_report_column_id,
    ieor.payroll_event_id,
    ieor.recurring_adjustment_request_id,
    ieor.fixed_adjustment_id,
    ieor.adjustment_category_id,

    -- Strings
    ieor.original_currency,
    ieor.original_value,
    ieor.original_value / forex.fx_rate as original_value_usd, 
    ieor.description,
    ieor.adjuster_type,
    ieor.status,
    ieor.payroll_event_reference,
    ieor.title,
    ieor.payroll_verification_status,
    ieor.decline_reason,
    ieor.adjustment_category_name,
    ieor.adjustment_category_group_name,
    ieor.payroll_report_column_system_name,
    ieor.escalation_reason,
    ieor.escalation_description,
    ieor.verified_by,

    -- Numerics
    ieor.amount,

    -- Booleans
    ieor.is_recurring,
    -- Dates

    -- Timestamps
    ieor.reviewed_at,
    ieor.created_at,
    ieor.updated_at,
    ieor.verified_at

    -- Semi-structured data

from {{ ref('int_eor_adjustment_requests') }} ieor
left join forex on forex.to_currency = ieor.original_currency
  and forex.conversion_date = date(ieor.created_at)