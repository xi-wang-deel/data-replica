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
    normalized_email as email,
    signup_route,
    source,
    other_source_input,

    -- Timestamps
    created_at,
    updated_at,
    verified_at,
    logged_out_at,
    resetted_at

from {{ active_snapshot('user_snapshot') }}

