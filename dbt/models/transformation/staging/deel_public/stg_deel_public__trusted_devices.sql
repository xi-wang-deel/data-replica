{{
    config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
    )
}}

select

    -- IDs
    id as trusted_device_id,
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
    created_at,
    updated_at,
    logged_out_at,
    trusted_at

from {{ active_snapshot('deel_public__trusted_devices_snapshot') }}