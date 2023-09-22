-- fact_withdrawal_notifications.sql

{{
  config(
    materialized = 'table',
    unique_key = 'withdrawal_notification_id',
    schema = 'payments',
    tags = ['hourly']
  )
}}

with withdrawal_notifications as (
    select *
    from {{ ref('stg_deel_payments__withdrawal_notification') }}
),

linked_to_withdrawal as (
    select
        id as withdrawal_notification_id,
        dbt_valid_from as linked_to_withdrawal_at,
        payment_id,
        lag(payment_id) over (partition by withdrawal_notification_id order by dbt_valid_from) as previous_payment_id
    from
        {{ ref('deel_payments__withdrawal_notifications_snapshot') }} as wns
    where wns._fivetran_deleted = false
    qualify ifnull(lag(payment_id) over (partition by withdrawal_notification_id order by dbt_valid_from), 0) != wns.payment_id
),

first_linked_to_withdrawal as (
    select
        withdrawal_notification_id,
        min(linked_to_withdrawal_at) as linked_to_withdrawal_at
    from linked_to_withdrawal
    group by 1
),

status_change as (
    select
        id as withdrawal_notification_id,
        dbt_valid_from as status_change_at,
        ops_review_status as new_status,
        lag(ops_review_status) over (partition by withdrawal_notification_id order by dbt_valid_from) as old_status
    from
        {{ ref('deel_payments__withdrawal_notifications_snapshot') }} as wns
    where wns._fivetran_deleted = false
    qualify ifnull(lag(ops_review_status) over (partition by withdrawal_notification_id order by dbt_valid_from), 'x') != wns.ops_review_status
),

moved_to_in_progress as (
    select
        withdrawal_notification_id,
        min(status_change_at) as moved_to_in_progress_at
    from status_change
    where new_status = 'IN_PROGRESS'
    group by 1
),

moved_to_completed as (
    select
        withdrawal_notification_id,
        min(status_change_at) as moved_to_completed_at
    from status_change
    where new_status = 'COMPLETED'
    group by 1
),

first_response_time as (
    select
        withdrawal_notification_id,
        min(updated_at) as first_response_time
    from
        withdrawal_notifications
    where ops_review_status not in ('PENDING')
    group by 1
),

first_completion_time as (
    select
        withdrawal_notification_id,
        min(updated_at) as first_completion_time
    from
        withdrawal_notifications
    where ops_review_status in ('COMPLETED', 'SKIPPED')
    group by 1
)

select
    -- IDs
    wn.withdrawal_notification_id,
    wn.payment_id,
    wn.external_ref,

    -- Strings
    wn.provider,
    wn.notification_type,
    wn.ops_review_status,
    wn.notes,
    wn.rfi_type,
    wn.payment_status,
    wn.payment_type,
    wn.provider_delay_duration,

    -- Numerics

    -- Booleans
    wn.is_known_error,

    -- Dates

    -- Timestamps
    wn.eta_at,
    wn.completed_at,
    wn.created_at,
    wn.updated_at,
    fltw.linked_to_withdrawal_at,
    mtip.moved_to_in_progress_at,
    mtc.moved_to_completed_at,
    frt.first_response_time,
    fct.first_completion_time,


    -- Semi-structured data
    wn.data
from
    withdrawal_notifications as wn
    left join first_linked_to_withdrawal as fltw
        on fltw.withdrawal_notification_id = wn.withdrawal_notification_id
    left join moved_to_in_progress as mtip
        on mtip.withdrawal_notification_id = wn.withdrawal_notification_id
    left join moved_to_completed as mtc
        on mtc.withdrawal_notification_id = wn.withdrawal_notification_id
    left join first_response_time as frt
        on frt.withdrawal_notification_id = wn.withdrawal_notification_id
    left join first_completion_time as fct
        on fct.withdrawal_notification_id = wn.withdrawal_notification_id
