-- deel_mobility_work_authorization_verifications.sql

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

with int_wav_sd as (
    select
        id,
        status,
        hours_to_process
    from {{ ref('int_deel_mobility__wav_stage_duration') }}
),

wav_decision_date as (
    select
        id,
        max(iff(is_last_stage = true, valid_from, null)) as wav_decision_date
    from {{ ref('int_deel_mobility__wav_stage_duration') }}
    group by 1
),

pivot_wav_stage_duration as (
    select
        id,
        ifnull(max(waiting_assignment), 0) as hours_in_waiting_assignment,
        ifnull(max(backlog), 0) as hours_in_backlog,
        ifnull(max(waiting_legal), 0) as hours_in_waiting_legal,
        ifnull(max(waiting_employee_info), 0) as hours_in_waiting_employee_info,
        ifnull(max(waiting_employee_document), 0) as hours_in_waiting_employee_document,
        ifnull(max(waiting_partner), 0) as hours_in_waiting_partner,
        ifnull(max(in_progress), 0) as hours_in_in_progress,
        ifnull(max(rejected), 0) as hours_in_rejected,
        ifnull(max(approved), 0) as hours_in_approved,
        ifnull(max(reopened), 0) as hours_in_reopened,
        ifnull(max(waiting_submission), 0) as hours_in_waiting_submission,
        hours_in_waiting_assignment + hours_in_backlog + hours_in_waiting_legal + hours_in_waiting_employee_info +
            hours_in_waiting_employee_document + hours_in_waiting_partner + hours_in_in_progress + hours_in_rejected
            + hours_in_approved + hours_in_reopened + hours_in_waiting_submission
        as total_hours_to_process_wav,
        hours_in_backlog + hours_in_in_progress as hours_to_process_wav_actionable_by_deel
    from int_wav_sd
        pivot(sum(hours_to_process) for
            status in ('WAITING_ASSIGNMENT', 'BACKLOG', 'WAITING_LEGAL', 'WAITING_EMPLOYEE_INFO', 'WAITING_SUBMISSION', 'WAITING_EMPLOYEE_DOCUMENT', 'WAITING_PARTNER',
            'EMPLOYEE_UPDATE', 'IN_PROGRESS', 'REJECTED', 'APPROVED', 'REOPENED')
            ) as cols (id, waiting_assignment, backlog, waiting_submission, waiting_legal, waiting_employee_info, waiting_employee_document,
            waiting_partner, in_progress, rejected, approved, reopened
            )
    group by 1
),

timestamps as (
    select *
    from {{ ref('int_deel_mobility__wav_status_timestamps') }}
),

final as (
    select
        wav.work_authorization_verification_id,
        pa.profile_id as applicant_profile_id,
        wav.applicant_id,
        c.organization_id,
        cs.contract_oid,
        ag.profile_id as agent_profile_id,
        ee.profile_id as employee_experience_profile_id,
        csm.profile_id as customer_success_profile_id,
        pa.full_name as applicant_full_name,
        pa.type as applicant_profile_type,
        ap.residence_country as applicant_residence_country,
        ap.nationality as applicant_nationality,
        c.company_name,
        wav.status,
        wsd.hours_in_waiting_assignment,
        wsd.hours_in_backlog,
        wsd.hours_in_waiting_legal,
        wsd.hours_in_waiting_employee_info,
        wsd.hours_in_waiting_employee_document,
        wsd.hours_in_waiting_partner,
        wsd.hours_in_in_progress,
        wsd.hours_in_rejected,
        wsd.hours_in_approved,
        wsd.hours_in_reopened,
        wav.type,
        wsd.hours_in_waiting_submission,
        wsd.total_hours_to_process_wav,
        wsd.hours_to_process_wav_actionable_by_deel,
        wdd.wav_decision_date,
        t.waiting_assignment_first_timestamp,
        t.waiting_assignment_last_timestamp,
        t.backlog_first_timestamp,
        t.backlog_last_timestamp,
        t.in_progress_first_timestamp,
        t.in_progress_last_timestamp,
        t.waiting_employee_info_first_timestamp,
        t.waiting_employee_info_last_timestamp,
        t.waiting_employee_document_first_timestamp,
        t.waiting_employee_document_last_timestamp,
        t.waiting_partner_first_timestamp,
        t.waiting_partner_last_timestamp,
        t.rejected_first_timestamp,
        t.rejected_last_timestamp,
        t.approved_first_timestamp,
        t.cancelled_first_timestamp,
        wav.created_at,
        wav.updated_at,
        round(datediff(minutes, wav.created_at, t.in_progress_first_timestamp) / 60, 1) as hours_to_first_response
    from
        {{ ref('stg_deel_mobility__work_authorization_verifications') }} as wav
        left join {{ ref('stg_deel_mobility__contracts') }} as cs
            on cs.id = wav.contract_id
        left join pivot_wav_stage_duration as wsd
            on wsd.id = wav.id
        left join wav_decision_date as wdd
            on wdd.id = wav.id
        left join {{ ref('stg_deel_mobility__visa_applicants') }} as ap
            on ap.id = wav.applicant_id
        left join {{ ref('stg_deel_mobility__companies') }} as c
            on c.company_id = wav.company_id
        left join {{ ref('stg_deel_mobility__agents') }} as a
            on a.agent_id = wav.agent_id
        left join {{ ref('stg_deel_mobility__profiles') }} as ag
            on ag.id = a.profile_id
        left join {{ ref('stg_deel_mobility__profiles') }} as pa
            on pa.id = ap.profile_id
        left join {{ ref('stg_deel_mobility__profiles') }} as csm
            on csm.id = wav.customer_success_id
        left join {{ ref('stg_deel_mobility__profiles') }} as ee
            on ee.id = wav.employee_experience_id
        left join timestamps as t
            on t.ticket_id = wav.id
)

select *
from final
