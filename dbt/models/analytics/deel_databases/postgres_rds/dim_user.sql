{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}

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

from {{ ref('stg_deel_public__users') }}
