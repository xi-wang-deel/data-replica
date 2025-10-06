-- stg_deel_public__mobile_mfa_devices

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        user_id,
        device_id,
        id as mobile_mfa_device_id,

        -- Strings
        device_model,
        device_os,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at::timestamp_tz as updated_at,
        created_at::timestamp_tz as created_at,
        opted_out_at::timestamp_tz as opted_out_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_public_stream', 'mobile_mfa_devices') }}
    where "_meta/op" != 'd'
)

select *
from final
