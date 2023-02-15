{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ['hourly', 'eor']
) }}

select
    -- IDs
    eor_sow_id,
    eor_contract_id,
    employee_template_id,
    client_template_id,
    employee_personal_id,

    -- Strings
    job_title,
    employee_legal_name,
    employee_email,
    employee_address,
    employee_nationality,
    employment_type,
    variable,
    organization_type,
    holidays_type,
    probation_period_type,
    scope,
    status,
    employee_qualification,
    eor_client_signature,
    eor_employee_signature,
    employee_signature,
    client_signature,

    -- Numerics
    employer_cost,
    management_fee,
    health_benefit,
    annual_variable_compensation,
    holidays,
    probation_period,
    management_fee_usd,
    salary,
    sick_leave_days,

    -- Booleans
    is_initial,

    -- Dates
    start_date,
    late_start_date,
    effective_date,
    end_date,

    -- Timestamps
    created_at,
    updated_at,
    sent_to_client_at,
    sent_to_employee_at,
    eor_client_signed_at,
    eor_employee_signed_at,
    client_signed_at,
    employee_signed_at,

    -- Variants
    amended_items,
    work_schedule,

    -- Custom
    amendments_order,
    is_last_amendment,
    created_date_category,
    amendment_admin_link,
    hours_since_last_sow_update,
    days_since_last_sow_update,
    business_hours_since_last_sow_update,
    business_days_since_last_sow_update,

    -- Custom processing times
    time_amendment_sent_to_client_to_signed_by_client_hours,
    time_amendment_sent_to_employee_to_signed_by_employee_hours,
    total_processing_time_hours,
    deel_processing_time_hours,

    -- Custom processing times excluding weekends
    time_amendment_sent_to_client_to_signed_by_client_business_hours,
    time_amendment_sent_to_employee_to_signed_by_employee_business_hours,
    total_processing_time_business_hours,
    deel_processing_time_business_hours

from
    {{ ref('stg_deel_public_eor__eor_sow') }}
