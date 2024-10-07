-- int_deel_mobility__via_status_timestamps.sql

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
        left join {{ ref('stg_deel_mobility__visa_immigration_assessments') }} as via
            on via.id = e.process_id
    where e.type = 'STATUS'
),

final as (
    select
        ticket_id,
        min(case when status = 'WAITING_ASSIGNMENT' then created_at end) as waiting_assignment_first_timestamp,
        max(case when status = 'WAITING_ASSIGNMENT' then created_at end) as waiting_assignment_last_timestamp,
        min(case when status = 'IN_PROGRESS' then created_at end) as in_progress_first_timestamp,
        max(case when status = 'IN_PROGRESS' then created_at end) as in_progress_last_timestamp,
        min(case when status = 'WAITING_FEE_APPROVAL' then created_at end) as waiting_fee_approval_first_timestamp,
        max(case when status = 'WAITING_FEE_APPROVAL' then created_at end) as waiting_fee_approval_last_timestamp,
        min(case when status = 'WAITING_INFORMATION' then created_at end) as waiting_information_first_timestamp,
        max(case when status = 'WAITING_INFORMATION' then created_at end) as waiting_information_last_timestamp,
        min(case when status = 'WAITING_FEE_PAYMENT' then created_at end) as waiting_fee_payment_first_timestamp,
        max(case when status = 'WAITING_FEE_PAYMENT' then created_at end) as waiting_fee_payment_last_timestamp,
        min(case when status = 'FEE_REJECTED' then created_at end) as fee_rejected_first_timestamp,
        max(case when status = 'FEE_REJECTED' then created_at end) as fee_rejected_last_timestamp,
        min(case when status = 'INELIGIBLE' then created_at end) as ineligible_first_timestamp,
        max(case when status = 'INELIGIBLE' then created_at end) as ineligible_last_timestamp,
        max(case when status in ('DONE', 'COMPLETED') then created_at end) as completed_first_timestamp,
        max(case when status = 'CANCELLED' then created_at end) as cancelled_first_timestamp
    from events
    group by 1
)

select *
from final

