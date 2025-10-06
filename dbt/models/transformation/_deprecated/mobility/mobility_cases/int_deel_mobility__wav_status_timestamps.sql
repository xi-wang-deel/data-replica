-- int_deel_mobility__wav_status_timestamps.sql

{{
  config(
    materialized = 'table',
    schema = 'mobility',
    enabled = false,
    tags = ['hourly']
  )
}}

with events as (
    select
        e.event_id,
        e.process_id as ticket_id,
        e.details['status']::string as status,
        e.created_at
    from
        {{ ref('stg_deel_mobility__event_log') }} as e
        left join {{ ref('stg_deel_mobility__work_authorization_verifications') }} as wav
            on wav.id = e.process_id
    where e.type = 'STATUS'
),

final as (
    select
        ticket_id,
        min(case when status = 'WAITING_ASSIGNMENT' then created_at end) as waiting_assignment_first_timestamp,
        max(case when status = 'WAITING_ASSIGNMENT' then created_at end) as waiting_assignment_last_timestamp,
        min(case when status = 'BACKLOG' then created_at end) as backlog_first_timestamp,
        max(case when status = 'BACKLOG' then created_at end) as backlog_last_timestamp,
        min(case when status = 'IN_PROGRESS' then created_at end) as in_progress_first_timestamp,
        max(case when status = 'IN_PROGRESS' then created_at end) as in_progress_last_timestamp,
        min(case when status = 'WAITING_EMPLOYEE_INFO' then created_at end) as waiting_employee_info_first_timestamp,
        max(case when status = 'WAITING_EMPLOYEE_INFO' then created_at end) as waiting_employee_info_last_timestamp,
        min(case when status = 'WAITING_EMPLOYEE_DOCUMENT' then created_at end) as waiting_employee_document_first_timestamp,
        max(case when status = 'WAITING_EMPLOYEE_DOCUMENT' then created_at end) as waiting_employee_document_last_timestamp,
        min(case when status = 'WAITING_PARTNER' then created_at end) as waiting_partner_first_timestamp,
        max(case when status = 'WAITING_PARTNER' then created_at end) as waiting_partner_last_timestamp,
        min(case when status = 'REJECTED' then created_at end) as rejected_first_timestamp,
        max(case when status = 'REJECTED' then created_at end) as rejected_last_timestamp,
        max(case when status = 'APPROVED' then created_at end) as approved_first_timestamp,
        max(case when status = 'CANCELLED' then created_at end) as cancelled_first_timestamp
    from events
    group by 1
)

select *
from final
