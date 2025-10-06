-- stg_deel_public__user_devices

{{
    config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
    )
}}

with final as (
    select

        -- IDs
        id as user_device_id,
        user_id,

        -- Strings
        country,
        city,
        ip,
        latitude,
        type,
        browser,
        fingerprint,
        device,
        user_agent,
        longitude,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        logged_out_at::timestamp_tz as logged_out_at,
        trusted_at::timestamp_tz as trusted_at

    from {{ source('deel_public_stream', 'user_devices') }}
    where "_meta/op" != 'd'
)

select *
from final
