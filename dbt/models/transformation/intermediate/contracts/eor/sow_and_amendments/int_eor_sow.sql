-- int_eor_sow.sql

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly', 'eor']
) }}

select

    -- IDs
    sow.eor_sow_id,
    sow.eor_contract_id,
    sow.employee_template_id,
    sow.client_template_id,
    sow.employee_personal_id,
    sow.seniority_id,
    sow.actioned_by,
    sow.requested_by,
    sow.previous_active_eorsow_id,

    -- Strings
    sow.job_title,
    sow.employee_legal_name,
    sow.employee_email,
    sow.employee_address,
    sow.employee_nationality,
    sow.employment_type,
    sow.variable,
    sow.organization_type,
    sow.holidays_type,
    sow.probation_period_type,
    sow.scope,
    sow.status,
    sow.employee_qualification,
    sow.eor_client_signature,
    sow.eor_employee_signature,
    sow.employee_signature,
    sow.client_signature,
    sow.amendment_type,
    sow.notice_period_type,
    sow.document_type,
    sow.currency,
    u.email as actioner_email,
    p.name as requester_name,
    p.email as requester_email,
    sow.job_code,

    -- Numerics
    sow.employer_cost,
    sow.management_fee,
    sow.health_benefit,
    sow.annual_variable_compensation,
    sow.holidays,
    sow.probation_period,
    sow.management_fee_usd,
    sow.salary,
    sow.sick_leave_days,
    sow.eor_management_fee,
    sow.eor_management_fee_usd,
    sow.notice_period_after_probation,
    sow.notice_period_during_probation,
    sow.work_hours_per_week,

    -- Booleans
    sow.is_initial,
    sow.is_created_by_admin,
    nullif(sow.amended_items_for_legal_review, '') is not null as is_legal_amendment,

    -- Dates
    sow.start_date,
    sow.late_start_date,
    sow.effective_date,
    convert_timezone(c.timezone, sow.effective_date) as effective_timezone,
    sow.end_date,
    sow.seniority_date,

    -- Timestamps
    sow.created_at,
    sow.updated_at,
    sow.sent_to_client_at,
    sow.sent_to_employee_at,
    sow.eor_client_signed_at,
    sow.eor_employee_signed_at,
    sow.client_signed_at,
    sow.employee_signed_at,
    c.eor_signed_ea_at as deel_countersign_ea_at,

    -- Variants
    sow.amended_items,
    sow.work_schedule,
    sow.amended_items_for_legal_review,

    -- Custom
    row_number() over (partition by sow.eor_contract_id order by sow.created_at asc) as amendments_order,
    iff(row_number() over (partition by sow.eor_contract_id order by sow.created_at desc) = 1 and amendments_order != 1, true, false)
        as is_last_amendment,
    iff(datediff('day', sow.created_at, current_date()) > 30, ' 30 days +', to_char(sow.created_at, 'yyyy-mm-dd')) as created_date_category,
    iff(sow.is_initial = false, concat('https://admin.deel.network/eor/', sow.eor_sow_id, '/amendment'), null) as amendment_admin_link,
    datediff(minute, sow.updated_at, current_timestamp()) / 60 as hours_since_last_sow_update,
    hours_since_last_sow_update / 24 as days_since_last_sow_update,
    {{ datediff_hours_excluding_weekends('sow.updated_at', current_timestamp()) }} as business_hours_since_last_sow_update,
    business_hours_since_last_sow_update / 24 as business_days_since_last_sow_update,
    coalesce(sow.eor_client_signed_at, current_timestamp()) as countersinged_at_or_now,
    iff(c.eor_signed_ea_at is not null, true, false) as is_ea_countersigned,
    iff(sow.created_at < c.eor_signed_ea_at, true, false) as is_amendment_pre_ea_countersignature,

    -- Custom processing times
    iff(sow.sent_to_client_at < sow.client_signed_at, datediff(minute, sow.sent_to_client_at, sow.client_signed_at) / 60, null)
        as time_amendment_sent_to_client_to_signed_by_client_hours,
    iff(sow.sent_to_employee_at < sow.employee_signed_at, datediff(minute, sow.sent_to_employee_at, sow.employee_signed_at) / 60, null)
        as time_amendment_sent_to_employee_to_signed_by_employee_hours,
    iff(
        sow.created_at < coalesce(sow.eor_client_signed_at, current_timestamp()),
        datediff(minute, sow.created_at, coalesce(sow.eor_client_signed_at, current_timestamp())) / 60,
        null
    ) as total_processing_time_hours,
    coalesce(total_processing_time_hours, 0)
    - coalesce(time_amendment_sent_to_client_to_signed_by_client_hours, 0)
    - coalesce(time_amendment_sent_to_employee_to_signed_by_employee_hours, 0) as deel_processing_time_hours,

    -- Custom processing times excluding weekends
    iff(sow.sent_to_client_at < sow.client_signed_at, {{ datediff_hours_excluding_weekends('sow.sent_to_client_at', 'sow.client_signed_at') }}, null)
        as time_amendment_sent_to_client_to_signed_by_client_business_hours,
    iff(
        sow.sent_to_employee_at < sow.employee_signed_at,
        {{ datediff_hours_excluding_weekends('sow.sent_to_employee_at', 'sow.employee_signed_at') }},
        null
    )
        as time_amendment_sent_to_employee_to_signed_by_employee_business_hours,
    iff(
        sow.created_at < coalesce(sow.eor_client_signed_at, current_timestamp()),
        {{ datediff_hours_excluding_weekends('sow.created_at', 'countersinged_at_or_now') }},
        null
    )
        as total_processing_time_business_hours,
    coalesce(total_processing_time_business_hours, 0)
    - coalesce(time_amendment_sent_to_client_to_signed_by_client_business_hours, 0)
    - coalesce(time_amendment_sent_to_employee_to_signed_by_employee_business_hours, 0) as deel_processing_time_business_hours

from
    {{ ref('stg_deel_public_eor__eor_sow') }} as sow
    left join {{ ref('stg_deel_public__users') }} as u on sow.actioned_by = u.user_id
    left join {{ ref('stg_deel_public__profile') }} as p on sow.requested_by = p.profile_id
    left join {{ ref('int_eor_contracts') }} as c on sow.eor_contract_id = c.eor_contract_id
