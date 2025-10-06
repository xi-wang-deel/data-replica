-- deel_mobility_visa_immigration_assessments.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'id',
    enabled = false,
    tags = ['hourly']
  )
}}

with int_via_sd as (
    select
        id,
        status,
        hours_to_process
    from {{ ref('int_deel_mobility__via_stage_duration') }}
),

via_decision_date as (
    select
        id,
        max(iff(is_last_stage = true, valid_from, null)) as via_decision_date
    from {{ ref('int_deel_mobility__via_stage_duration') }}
    group by 1
),

pivot_via_stage_duration as (
    select
        id,
        ifnull(max(waiting_assignment), 0) as hours_in_waiting_assignment,
        ifnull(max(backlog), 0) as hours_in_backlog,
        ifnull(max(waiting_fee_payment), 0) as hours_in_waiting_fee_payment,
        ifnull(max(waiting_fee_approval), 0) as hours_in_waiting_fee_approval,
        ifnull(max(waiting_information), 0) as hours_in_waiting_information,
        ifnull(max(employee_update), 0) as hours_in_employee_update,
        ifnull(max(in_progress), 0) as hours_in_in_progress,
        ifnull(max(ineligible), 0) as hours_in_ineligible,
        ifnull(max(done), 0) as hours_in_done,
        ifnull(max(reopened), 0) as hours_in_reopened,
        hours_in_waiting_assignment + hours_in_backlog + hours_in_waiting_fee_payment +
            hours_in_waiting_fee_approval + hours_in_waiting_information + hours_in_employee_update + hours_in_in_progress +
            hours_in_ineligible + hours_in_done + hours_in_reopened
        as total_hours_to_process_via,
        hours_in_backlog + hours_in_in_progress as hours_to_process_via_actionable_by_deel
    from int_via_sd
        pivot(sum(hours_to_process) for
            status in ('WAITING_ASSIGNMENT', 'BACKLOG', 'WAITING_FEE_PAYMENT', 'WAITING_FEE_APPROVAL', 'WAITING_INFORMATION',
            'EMPLOYEE_UPDATE', 'IN_PROGRESS', 'INELIGIBLE', 'DONE', 'CANCELLED', 'REOPENED')
            ) as cols (id, waiting_assignment, backlog, waiting_fee_payment, waiting_fee_approval,
                waiting_information, employee_update, in_progress, ineligible, done, reopened
            )
    group by 1
),

timestamps as (
    select *
    from {{ ref('int_deel_mobility__via_status_timestamps') }}
),

final as (
    select
        via.id,
        pa.profile_id as applicant_profile_id,
        via.applicant_id,
        c.organization_id,
        ag.profile_id as agent_profile_id,
        ee.profile_id as employee_experience_profile_id,
        csm.profile_id as customer_success_profile_id,
        co.contract_oid,
        pa.full_name as applicant_full_name,
        pa.type as applicant_profile_type,
        ap.residence_country as applicant_residence_country,
        ap.nationality as applicant_nationality,
        c.company_name,
        via.status,
        via.note,
        via.via_type,
        vsd.hours_in_waiting_assignment,
        vsd.hours_in_backlog,
        vsd.hours_in_waiting_fee_payment,
        vsd.hours_in_waiting_fee_approval,
        vsd.hours_in_waiting_information,
        vsd.hours_in_employee_update,
        vsd.hours_in_in_progress,
        vsd.hours_in_ineligible,
        vsd.hours_in_done,
        vsd.hours_in_reopened,
        vsd.total_hours_to_process_via,
        vsd.hours_to_process_via_actionable_by_deel,
        vdd.via_decision_date,
        t.waiting_assignment_first_timestamp,
        t.waiting_assignment_last_timestamp,
        t.in_progress_first_timestamp,
        t.in_progress_last_timestamp,
        t.waiting_fee_approval_first_timestamp,
        t.waiting_fee_approval_last_timestamp,
        t.waiting_information_first_timestamp,
        t.waiting_information_last_timestamp,
        t.waiting_fee_payment_first_timestamp,
        t.waiting_fee_payment_last_timestamp,
        t.fee_rejected_first_timestamp,
        t.fee_rejected_last_timestamp,
        t.ineligible_first_timestamp,
        t.ineligible_last_timestamp,
        t.completed_first_timestamp,
        t.cancelled_first_timestamp,
        via.created_at,
        via.updated_at,
        round(datediff(minutes, via.created_at, t.in_progress_first_timestamp) / 60, 1) as hours_to_first_response
    from
        {{ ref('stg_deel_mobility__visa_immigration_assessments') }} as via
        left join pivot_via_stage_duration as vsd
            on vsd.id = via.id
        left join via_decision_date as vdd
            on vdd.id = via.id
        left join {{ ref('stg_deel_mobility__visa_applicants') }} as ap
            on ap.id = via.applicant_id
        left join {{ ref('stg_deel_mobility__companies') }} as c
            on c.company_id = via.company_id
        left join {{ ref('stg_deel_mobility__contracts') }} as co
            on co.id = via.contract_id
        left join {{ ref('stg_deel_mobility__agents') }} as a
            on a.agent_id = via.agent_id
        left join {{ ref('stg_deel_mobility__profiles') }} as ag
            on ag.id = a.profile_id
        left join {{ ref('stg_deel_mobility__profiles') }} as pa
            on pa.id = ap.profile_id
        left join {{ ref('stg_deel_mobility__profiles') }} as csm
            on csm.id = via.customer_success_id
        left join {{ ref('stg_deel_mobility__profiles') }} as ee
            on ee.id = via.employee_experience_id
        left join timestamps as t
            on t.ticket_id = via.id
)

select *
from final
