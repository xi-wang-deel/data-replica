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
    source,
    other_source_input,
    ip,
    user_agent,
    finger_print,
    totp_secret,
    affiliate,
    reason_blocked,
    lastlogindata,

    -- Booleans
    can_fallback_to_email_otp,
    is_blocked,

    -- Integers
    totp_retry,
    attempts,

    -- Timestamps
    created_at,
    updated_at,
    verified_at,
    logged_out_at,
    resetted_at,
    password_changed_at

from {{ active_snapshot('user_snapshot') }}


