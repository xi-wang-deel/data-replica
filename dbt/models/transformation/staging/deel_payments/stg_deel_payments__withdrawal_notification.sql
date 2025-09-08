-- stg_deel_payments__withdrawal_notification

{{
  config(
    materialized = 'view',
    schema = 'deel_payments',
    tags = ['hourly']
  )
}}

with final as (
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
        data['duration']::text as provider_delay_duration,

        -- Numerics

        -- Booleans
        is_known_error,

        -- Dates

        -- Timestamps
        data['eta']['timestamp']::timestamp_tz as eta_at,
        completed_at::timestamp_tz as completed_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,

        -- Semi-structured data
        data
    from {{ source('deel_payments_stream', 'withdrawalnotification') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final
