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
        data['eta']['timestamp']::timestamp_ntz as eta_at,
        completed_at::timestamp_ntz as completed_at,
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,

        -- Semi-structured data
        parse_json(data) as data
    from {{ source('deel_payments_stream', 'withdrawalnotification') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final
