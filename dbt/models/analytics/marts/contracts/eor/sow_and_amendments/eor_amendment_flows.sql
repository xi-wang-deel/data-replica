-- eor_amendment_flows.sql

{{ config(
    materialized = "table",
    unique_key = 'amendment_flow_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ['hourly', 'eor']
) }}

with final as (

    select

        --primary key
        amendment_id,

        --ids
        eor_contract_id,
        eor_sow_id,
        seniority_id,
        payroll_event_id,
        requested_by_client_id,
        active_eor_sow_id,
        x_state_template_id,
        amendment_approval_invitee_id,
        amendment_approval_inviter_id,
        contract_change_request_id,

        --strings
        amendment_items,
        job_title,
        scope,
        employee_nationality,
        time_off_type,
        probation_period_type_for_definite,
        employment_type,
        amendment_type,
        document_type,
        void_deadline_type,
        rejection_reason,
        custom_amendment_type,
        custom_amendment_context,
        custom_amendment_description,
        note_to_employee,
        source,

        --numerics
        holidays,
        probation_period,
        salary,
        work_hours_per_week,
        sick_leave_days,

        --booleans
        is_hrx_action_needed,
        is_admin,

        --dates
        effective_date,
        start_date,
        end_date,
        void_deadline,

        --timestamps
        created_at,
        updated_at,
        amendment_activated_timestamp,
        amendment_submitted_by_client_timestamp,
        amendment_sow_sent_to_client_first_timestamp,
        amendment_sow_sent_to_client_last_timestamp,
        amendment_sow_signed_by_client_timestamp,
        amendment_ea_sent_to_employee_first_timestamp,
        amendment_ea_sent_to_employee_last_timestamp,
        amendment_ea_sent_signed_by_employee_timestamp,
        amendment_rejected_by_deel_timestamp,
        amendment_cancelled_by_client_timestamp,
        amendment_ea_countersigned_by_deel_timestamp,
        amendment_approval_invited_at,

        --semi structured data
        machine_instance,
        legal_context,
        rejection_context,
        current_statuses_admin_platform_names

    from {{ ref('int_eor_amendment_flows') }}

)

select *
from final
