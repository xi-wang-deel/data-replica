-- stg_payments__payment_request_activity_logs.sql

{{
  config(
    materialized = 'view',
    schema = 'payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        user_id,
        payment_request_id,
        id as activity_log_id,

        -- Strings
        message,
        user_name,
        action,

        -- Numerics
        occurrence,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        flow_published_at::timestamp_tz as _fivetran_synced,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_payments_stream', 'payment_request_activity_logs') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final
