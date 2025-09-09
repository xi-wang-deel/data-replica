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
        employercost as employer_cost,
        managementfee as management_fee,
        healthbenefit as health_benefit,
        variablecompensation as annual_variable_compensation,
        holidays,
        probationperiod as probation_period,
        managementfeeusd as management_fee_usd,
        salary,
        sick_leave_days,
        eor_management_fee,
        eor_management_fee_usd,
        notice_period_after_probation,
        notice_period_during_probation,
        work_hours_per_week,

        -- Booleans
        initial as is_initial,
        is_created_by_admin,

        -- Dates
        startdate as start_date,
        latestart as late_start_date,
        effectivedate as effective_date,
        enddate as end_date,
        seniority_date,

        -- Timestamps
        createdat as created_at,
        updatedat as updated_at,
        deletedat as deleted_at,
        senttoclientat as sent_to_client_at,
        senttoemployeeat as sent_to_employee_at,
        eorclientsignedat as eor_client_signed_at,
        eoremployeesignedat as eor_employee_signed_at,
        clientsignedat as client_signed_at,
        employeesignedat as employee_signed_at,
        job_categorisation_validated_by_ai_at,

        -- Variants
        amendeditems::string as amended_items,
        workschedule::string as work_schedule,
        amendeditemsforlegalreview::string as amended_items_for_legal_review

    from {{ source('deel_public', 'eorsow') }}
    where
        _fivetran_deleted = false
        and deletedat is null
)

select *
from final
