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

with final as (
    select
        -- IDs
        withdrawal_notification_id,
        payment_id,
        external_ref,

        -- Strings
        provider,
        notification_type,
        ops_review_status,
        notes,
        rfi_type,
        payment_status,
        payment_type,
        provider_delay_duration,

        -- Numerics

        -- Booleans
        is_known_error,
        is_linked_to_payment,

        -- Dates

        -- Timestamps
        completed_at,
        created_at,
        updated_at,
        linked_to_withdrawal_at,
        moved_to_in_progress_at,
        moved_to_completed_at,
        linked_payment_created_at,
        first_response_time,
        first_completion_time,
        eta_at

        -- semi structured data
    from {{ ref('fact_withdrawal_notifications') }}
)

select *
from final
