-- int_eor_amendment_flows.sql

{{
  config(
    materialized = 'table',
    unique_key = 'amendment_id',
    schema = 'contracts',
    tags = ['hourly']
  )
}}

-- Obtain timestamps for each critical amendment event. Get min and max for events that can happen multiple times
with timestamps as (

    select
        amendment_flow_id,
        max(case when amendment_transition_step = 'ACTIVATE' then next_status_timestamp end)
            as amendment_activated_timestamp,
        max(case when amendment_transition_step = 'CLIENT_CONFIRM' then next_status_timestamp end)
            as amendment_submitted_by_client_timestamp,
        min(case when amendment_transition_step = 'NEEDS_CLIENT_SIGNATURE' then next_status_timestamp end)
            as amendment_sow_sent_to_client_first_timestamp,
        max(case when amendment_transition_step = 'NEEDS_CLIENT_SIGNATURE' then next_status_timestamp end)
            as amendment_sow_sent_to_client_last_timestamp,
        max(case when amendment_transition_step = 'CLIENT_SIGN' then next_status_timestamp end)
            as amendment_sow_signed_by_client_timestamp,
        min(case when amendment_transition_step = 'NEEDS_EMPLOYEE_SIGNATURE' then next_status_timestamp end)
            as amendment_ea_sent_to_employee_first_timestamp,
        max(case when amendment_transition_step = 'NEEDS_EMPLOYEE_SIGNATURE' then next_status_timestamp end)
            as amendment_ea_sent_to_employee_last_timestamp,
        max(case when amendment_transition_step = 'EMPLOYEE_SIGN' then next_status_timestamp end)
            as amendment_ea_sent_signed_by_employee_timestamp,
        max(case when amendment_transition_step = 'REJECT' then next_status_timestamp end)
            as amendment_rejected_by_deel_timestamp,
        max(case when amendment_transition_step = 'CANCEL' then next_status_timestamp end)
            as amendment_cancelled_by_client_timestamp,
        max(case when amendment_transition_step = 'EA_COUNTERSIGN' then next_status_timestamp end)
            as amendment_ea_countersigned_by_deel_timestamp
    from {{ ref('int_eor_amendment_logs_aggregated') }}
    group by 1

),

-- Get admin platform naming for current statuses per Amendment flow
current_statuses as (

    select
        amendment_flow_id,
        max_by(next_statuses_admin_platform, next_status_timestamp) as current_statuses_admin_platform_names
    from {{ ref('int_eor_amendment_logs_aggregated') }}
    group by 1

),

custom_amendment_items as (

    select
        amendment_flow_id,
        case
            when type = 'FIELD' then initcap(regexp_replace(context, '([a-z0-9])([A-Z])', '\\1 \\2')) -- Convert from camelCase
            else 'Other'
        end as custom_amendment_type,
        context as custom_amendment_context,
        description as custom_amendment_description,
        rejection_reason
    from {{ ref('stg_deel_eor_experience__custom_amendment_items') }}

),

custom_amendment_items_aggregated as (

    select
        amendment_flow_id,
        listagg(distinct custom_amendment_type, ', ') as custom_amendment_type,
        listagg(distinct custom_amendment_context, ', ') as custom_amendment_context,
        listagg(distinct custom_amendment_description, ', ') as custom_amendment_description,
        listagg(distinct rejection_reason, ', ') as rejection_reason
    from custom_amendment_items
    group by 1

),

all_amendment_items_aggregated as (

    select
        amendment_flow_id,
        listagg(distinct item, ', ') as amendment_items
    from {{ ref('int_eor_amendment_flow_items') }}
    group by 1

),

final as (

    select

        --primary key
        flows.amendment_id,

        --ids

        flows.eor_contract_id,
        flows.eor_sow_id,
        flows.seniority_id,
        flows.payroll_event_id,
        flows.requested_by_client_id,
        flows.active_eor_sow_id,
        flows.x_state_template_id,
        ccr.amendment_approval_invitee_id,
        ccr.amendment_approval_inviter_id,
        flows.contract_change_request_id,

        --strings
        aia.amendment_items,
        flows.job_title,
        flows.scope,
        flows.employee_nationality,
        flows.time_off_type,
        flows.probation_period_type_for_definite,
        flows.employment_type,
        flows.amendment_type,
        flows.document_type,
        flows.void_deadline_type,
        coalesce(cai.rejection_reason, flows.rejection_reason) as rejection_reason,
        cai.custom_amendment_type,
        cai.custom_amendment_context,
        cai.custom_amendment_description,
        ccr.note_to_employee,
        flows.source,

        --numerics
        flows.holidays,
        flows.probation_period,
        flows.salary,
        flows.work_hours_per_week,
        flows.sick_leave_days,

        --booleans
        flows.is_hrx_action_needed,
        flows.is_admin,

        --dates
        flows.effective_date,
        flows.start_date,
        flows.end_date,
        flows.void_deadline,

        --timestamps
        flows.created_at,
        flows.updated_at,
        timestamps.amendment_activated_timestamp,
        timestamps.amendment_submitted_by_client_timestamp,
        timestamps.amendment_sow_sent_to_client_first_timestamp,
        timestamps.amendment_sow_sent_to_client_last_timestamp,
        timestamps.amendment_sow_signed_by_client_timestamp,
        timestamps.amendment_ea_sent_to_employee_first_timestamp,
        timestamps.amendment_ea_sent_to_employee_last_timestamp,
        timestamps.amendment_ea_sent_signed_by_employee_timestamp,
        timestamps.amendment_rejected_by_deel_timestamp,
        timestamps.amendment_cancelled_by_client_timestamp,
        timestamps.amendment_ea_countersigned_by_deel_timestamp,
        ccr.amendment_approval_invited_at,

        --semi structured data
        flows.machine_instance,
        flows.legal_context,
        flows.rejection_context,
        current_statuses.current_statuses_admin_platform_names

    from {{ ref('stg_deel_eor_experience__amendment_flows') }} as flows
        left join current_statuses
            on flows.amendment_id = current_statuses.amendment_flow_id
        left join timestamps
            on flows.amendment_id = timestamps.amendment_flow_id
        left join custom_amendment_items_aggregated as cai
            on flows.amendment_id = cai.amendment_flow_id
        left join all_amendment_items_aggregated as aia
            on flows.amendment_id = aia.amendment_flow_id
        left join {{ ref('stg_deel_eor_experience__contract_change_requests') }} as ccr
            on flows.amendment_id = ccr.amendment_flow_id

)

select *
from final
