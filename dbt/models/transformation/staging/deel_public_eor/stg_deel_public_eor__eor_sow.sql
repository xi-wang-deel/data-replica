{{ config(
    materialized = "table",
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
    work_schedule,

    -- Custom
    row_number() over(partition by eor_contract_id order by created_at asc) as amendments_order,
    iff(row_number() over(partition by eor_contract_id order by created_at desc) = 1 and amendments_order != 1, true, false) as is_last_amendment,
    iff(datediff('day', created_at, current_date()) > 30, ' 30 days +', to_char(created_at, 'yyyy-mm-dd')) as created_date_category,
    iff(is_initial = false, concat('https://admin.deel.network/eor/', eor_sow_id, '/amendment'), null) as amendment_admin_link,
    datediff(minute, updated_at, current_timestamp()) / 60 as hours_since_last_sow_update,
    hours_since_last_sow_update / 24 as days_since_last_sow_update,
    {{ datediff_hours_excluding_weekends('updated_at', current_timestamp()) }} as business_hours_since_last_sow_update,
    business_hours_since_last_sow_update / 24 as business_days_since_last_sow_update,
    coalesce(eor_client_signed_at, current_timestamp()) as countersinged_at_or_now,

    -- Custom processing times
    iff(sent_to_client_at < client_signed_at, datediff(minute, sent_to_client_at, client_signed_at) / 60, null) as time_amendment_sent_to_client_to_signed_by_client_hours,
    iff(sent_to_employee_at < employee_signed_at, datediff(minute, sent_to_employee_at, employee_signed_at) / 60, null) as time_amendment_sent_to_employee_to_signed_by_employee_hours,
    iff(created_at < coalesce(eor_client_signed_at, current_timestamp()), datediff(minute, created_at, coalesce(eor_client_signed_at, current_timestamp())) / 60, null) as total_processing_time_hours,
    coalesce(total_processing_time_hours, 0) - coalesce(time_amendment_sent_to_client_to_signed_by_client_hours, 0) - coalesce(time_amendment_sent_to_employee_to_signed_by_employee_hours, 0) as deel_processing_time_hours,

    -- Custom processing times excluding weekends
    iff(sent_to_client_at < client_signed_at, {{ datediff_hours_excluding_weekends('sent_to_client_at', 'client_signed_at') }}, null) as time_amendment_sent_to_client_to_signed_by_client_business_hours,
    iff(sent_to_employee_at < employee_signed_at, {{ datediff_hours_excluding_weekends('sent_to_employee_at', 'employee_signed_at') }}, null) as time_amendment_sent_to_employee_to_signed_by_employee_business_hours,
    iff(created_at < coalesce(eor_client_signed_at, current_timestamp()), {{ datediff_hours_excluding_weekends('created_at', 'countersinged_at_or_now') }}, null) as total_processing_time_business_hours,
    coalesce(total_processing_time_business_hours, 0) - coalesce(time_amendment_sent_to_client_to_signed_by_client_business_hours, 0) - coalesce(time_amendment_sent_to_employee_to_signed_by_employee_business_hours, 0) as deel_processing_time_business_hours

from
    {{ active_snapshot('eor_sow_snapshot') }}
