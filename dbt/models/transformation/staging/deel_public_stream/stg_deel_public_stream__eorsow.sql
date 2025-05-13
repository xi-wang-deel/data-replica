-- stg_deel_public_stream__eorsow

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select
        -- Primary Key
        id as eorsow_id,

        -- IDs
        clienttemplateid,
        voiddeadline,
        voiddeadlinetype,
        employeepersonalid,
        employeetemplateid,
        holidays,
        voiditems,
        variable_compensation_ids,
        previous_active_eorsow_id,
        seniorityid,
        work_schedule_id,
        incentive_plan_id,
        holidaystype,
        eorcontractid,
        fixed_adjustment_ids,
        amendment_flow_id,

        -- Strings
        document_type,
        qualifications_for_consultant,
        employeeaddress,
        jobtitle,
        notice_period_type,
        currency,
        project_duties_for_consultant,
        timeofftype,
        employmentstate,
        clientsignature,
        job_code,
        probation_period_type_for_definite,
        employeenationality,
        job_category,
        employeeemail,
        client_job_title,
        variable,
        organizationtype,
        amendment_type,
        employeesignature,
        eoremployeesignature,
        status,
        probationperiodtype,
        scope,
        project_title_for_consultant,
        employmenttype,
        working_time_arrangement,
        eorclientsignature,
        employeelegalname,
        "_meta/op" as meta_op,
        employeequalification,

        -- Numerics
        healthbenefit,
        probationperiod,
        eor_management_fee_usd,
        working_days_per_year,
        requested_by,
        actioned_by,
        notice_period_after_probation,
        notice_period_during_probation,
        sick_leave_days,
        salary,
        employercost,
        work_hours_per_week,
        terminationnoticedaysamount,

        -- Booleans
        is_used_for_employee_activation,
        is_created_by_admin,
        setup_fee_waived,
        initial,

        -- Dates

        -- Timestamps

        -- Semi-structured data
        eor_changed_amendment_items,
        amendeditemsforlegalreview,
        workschedule,
        data,
        amendeditems,

        -- Other
        employeesignedat,
        effectivedate,
        deletedat,
        latestart,
        updatedat,
        senttoclientat,
        eorclientsignedat,
        enddate,
        createdat,
        startdate,
        flow_published_at,
        senttoemployeeat,
        clientsignedat,
        eoremployeesignedat

    from {{ source('deel_public_stream', 'eorsow_live') }}
    where "_meta/op" != 'd'
)

select *
from final
