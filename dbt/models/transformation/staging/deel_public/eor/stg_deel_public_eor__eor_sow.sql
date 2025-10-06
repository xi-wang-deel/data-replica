-- stg_deel_public_eor__eor_sow.sql

{{ config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly', 'eor']
) }}

with final as (
    select
        -- IDs
        id as eor_sow_id,
        eorcontractid as eor_contract_id,
        employeetemplateid as employee_template_id,
        clienttemplateid as client_template_id,
        employeepersonalid as employee_personal_id,
        seniorityid as seniority_id,
        actioned_by,
        requested_by,
        previous_active_eorsow_id,

        -- Strings
        trim(jobtitle) as job_title,
        employeelegalname as employee_legal_name,
        employeeemail as employee_email,
        employeeaddress as employee_address,
        employeenationality as employee_nationality,
        lower(replace(employmenttype, '-', ' ')) as employment_type,
        variable,
        organizationtype as organization_type,
        holidaystype as holidays_type,
        probationperiodtype as probation_period_type,
        scope,
        lower(status) as status,
        lower(employeequalification) as employee_qualification,
        eorclientsignature as eor_client_signature,
        eoremployeesignature as eor_employee_signature,
        employeesignature as employee_signature,
        clientsignature as client_signature,
        amendment_type,
        notice_period_type,
        document_type,
        timeofftype as time_off_type,
        currency,
        job_category,
        job_code,

        -- Numerics
        try_to_number(employercost::varchar) as employer_cost,
        null::number as management_fee,
        try_to_number(healthbenefit::varchar) as health_benefit,
        null::number as annual_variable_compensation,
        holidays,
        probationperiod as probation_period,
        null::number as management_fee_usd,
        try_to_number(salary::varchar) as salary,
        sick_leave_days,
        null::number as eor_management_fee,
        try_to_number(eor_management_fee_usd::varchar) as eor_management_fee_usd,
        notice_period_after_probation,
        notice_period_during_probation,
        work_hours_per_week,

        -- Booleans
        initial as is_initial,
        is_created_by_admin,

        -- Dates
        startdate::timestamp_tz as start_date,
        latestart::timestamp_tz as late_start_date,
        effectivedate::timestamp_tz as effective_date,
        enddate::timestamp_tz as end_date,
        seniority_date::timestamp_tz as seniority_date,

        -- Timestamps
        createdat::timestamp_tz as created_at,
        updatedat::timestamp_tz as updated_at,
        deletedat::timestamp_tz as deleted_at,
        senttoclientat::timestamp_tz as sent_to_client_at,
        senttoemployeeat::timestamp_tz as sent_to_employee_at,
        eorclientsignedat::timestamp_tz as eor_client_signed_at,
        eoremployeesignedat::timestamp_tz as eor_employee_signed_at,
        clientsignedat::timestamp_tz as client_signed_at,
        employeesignedat::timestamp_tz as employee_signed_at,
        job_categorisation_validated_by_ai_at::timestamp_tz as job_categorisation_validated_by_ai_at,

        -- Variants
        amendeditems::string as amended_items,
        workschedule::string as work_schedule,
        amendeditemsforlegalreview::string as amended_items_for_legal_review

    from {{ source('deel_public_stream', 'eorsow') }}
    where
        "_meta/op" != 'd'
        and deletedat is null
)

select *
from final
