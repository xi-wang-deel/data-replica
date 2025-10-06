-- stg_deel_eor_experience__amendment_flows.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly'],
  )
}}

with final as (
    select

        --primary key
        id as amendment_id,

        --ids
        x_state_template_id,
        eor_contract_id,
        eor_sow_id,
        seniority_id,
        payroll_event_id,
        requested_by as requested_by_client_id,
        active_eor_sow_id,
        contract_change_request_id,

        --strings
        job_title,
        scope,
        employee_nationality,
        time_off_type,
        probation_period_type_for_definite,
        employment_type,
        amendment_type,
        document_type,
        void_deadline_type,
        rejection_context['rejectionReason']::string as rejection_reason,
        source,

        --numerics
        holidays,
        probation_period,
        try_to_number(salary::varchar) as salary,
        try_to_number(work_hours_per_week::varchar) as work_hours_per_week,
        sick_leave_days,

        --booleans
        is_hrx_action_needed,
        is_admin,

        --dates
        effective_date::timestamp_tz as effective_date,
        start_date::timestamp_tz as start_date,
        end_date::timestamp_tz as end_date,
        void_deadline::timestamp_tz as void_deadline,

        --timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,

        --semi structured data
        parse_json(machine_instance) as machine_instance,
        parse_json(legal_context) as legal_context,
        parse_json(rejection_context) as rejection_context

    from {{ source('deel_eor_experience_stream', 'amendment_flows') }}
    where "_meta/op" != 'd'
)

select *
from final
