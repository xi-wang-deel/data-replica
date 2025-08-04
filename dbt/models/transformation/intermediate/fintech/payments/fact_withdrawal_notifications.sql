-- fact_withdrawal_notifications.sql

{{
  config(
    materialized = 'table',
    unique_key = 'withdrawal_notification_id',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with withdrawal_notifications as (
    select
        withdrawal_notification_id,
        payment_id,
        external_ref,

        provider,
        notification_type,
        ops_review_status,
        notes,
        rfi_type,
        payment_status,
        payment_type,
        provider_delay_duration,

        is_known_error,

        eta_at,
        completed_at,
        created_at,
        updated_at
    from {{ ref('stg_deel_payments__withdrawal_notification') }}
),

notification_milestones as (
    select
        withdrawal_notification_id,
        min(iff(ops_review_status not in ('PENDING'), updated_at, null)) as first_response_time,
        min(iff(ops_review_status in ('COMPLETED', 'SKIPPED'), updated_at, null)) as first_completion_time
    from withdrawal_notifications
    group by 1
),

notification_snapshot_milestones as (
    select
        id as withdrawal_notification_id,
        min(iff(payment_id is not null, dbt_valid_from, null)) as linked_to_withdrawal_at,
        min(iff(ops_review_status = 'IN_PROGRESS', dbt_valid_from, null)) as moved_to_in_progress_at,
        min(iff(ops_review_status = 'COMPLETED', dbt_valid_from, null)) as moved_to_completed_at
    from {{ ref('deel_payments__withdrawal_notifications_snapshot') }}
    where _fivetran_deleted = false
    group by 1
),

payments as (
    select
        payment_id,
        created_at
    from {{ ref('int_payments_payment') }}
    where
        is_treasury_transfer_payment = false
        and is_payment_request_part_payment = false
),

final as (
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
        p.payment_id is not null as is_linked_to_payment,

        -- Dates

        -- Timestamps
        wn.eta_at,
        wn.completed_at,
        wn.created_at,
        wn.updated_at,
        nsm.linked_to_withdrawal_at,
        nsm.moved_to_in_progress_at,
        nsm.moved_to_completed_at,
        nm.first_response_time,
        nm.first_completion_time,
        p.created_at as linked_payment_created_at

        -- Semi-structured data
    from
        withdrawal_notifications as wn
        left join notification_milestones as nm
            on wn.withdrawal_notification_id = nm.withdrawal_notification_id
        left join notification_snapshot_milestones as nsm
            on wn.withdrawal_notification_id = nsm.withdrawal_notification_id
        left join payments as p
            on wn.payment_id = p.payment_id
)

select *
from final
