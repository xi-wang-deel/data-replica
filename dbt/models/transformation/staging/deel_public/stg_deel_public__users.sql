{{
    config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
    )
}}

select

    -- IDs
    user_id,

    -- Strings
    email,
    password_digest,
    salt,
    firebase,
    normalized_email,
    is_blocked,
    source,
    other_source_input,
    ip,
    user_agent,
    finger_print,
    totp_secret,
    affiliate,
    reason_blocked,
    attempts,

    -- Timestamps
    created_at,
    updated_at,
    verified_at,
    logged_out_at,
    resetted_at

from {{ active_snapshot('user_snapshot') }}


