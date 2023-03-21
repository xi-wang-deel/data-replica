{{
  config(
    materialized = 'view',
    schema = 'deel_payments',
    tags = ['hourly']
  )
}}

select
    -- IDs
    id as withdrawal_notification_id,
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

    -- Numerics

    -- Booleans
    is_known_error,

    -- Dates

    -- Timestamps
    completed_at,
    created_at,
    updated_at,

    -- Semi-structured data
    data
from {{ active_snapshot('deel_payments__withdrawal_notification_snapshot') }}
