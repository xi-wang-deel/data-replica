-- withdrawal_notifications.sql

{{
  config(
    materialized = 'table',
    unique_key = 'withdrawal_notification_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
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

        completed_at,
        created_at,
        updated_at,
        linked_to_withdrawal_at,
        moved_to_in_progress_at,
        moved_to_completed_at,
        first_response_time,
        first_completion_time,
        eta_at,

        data
    from {{ ref('fact_withdrawal_notifications') }}
),

payments as (
    select
        payment_id,
        created_at
    from {{ ref('fact_payments') }}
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
    p.payment_id is not null as is_linked_to_payment,

    -- Dates

    -- Timestamps
    wn.completed_at,
    wn.created_at,
    wn.updated_at,
    wn.linked_to_withdrawal_at,
    wn.moved_to_in_progress_at,
    wn.moved_to_completed_at,
    p.created_at as linked_payment_created_at,
    wn.first_response_time,
    wn.first_completion_time,
    wn.eta_at,

    -- semi structured data
    wn.data
from
    withdrawal_notifications as wn
    left join payments as p
        on p.payment_id = wn.payment_id
