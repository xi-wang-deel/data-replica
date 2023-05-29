{{ config(
    materialized = "view",
    schema = "deel_public",
    tags = ['hourly', 'eor']
) }}

select

    -- IDs
    eor_sow_id,
    eor_contract_id,
    employee_template_id,
    client_template_id,
    employee_personal_id,
    seniority_id,
    actioned_by,
    requested_by,
    previous_active_eorsow_id,

    -- Strings
    trim(job_title) as job_title,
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
    amendment_type,
    notice_period_type,
    document_type,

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
    eor_management_fee,
    eor_management_fee_usd,
    notice_period_after_probation,
    notice_period_during_probation,

    -- Booleans
    initial as is_initial,
    is_created_by_admin,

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
    work_schedule

from
    {{ active_snapshot('eor_sow_snapshot') }}
