{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sorted_public',
    tags = ['sorted','hourly']
  )
}}


select

    -- IDs
    au.auth_user_id,
    au.deel_profile_id,

    -- Strings
    au.last_name,
    -- au.password,
    au.deel_profile_type,
    au.first_name,
    au.email,
    au.username,

    -- Numerics

    -- Booleans
    au.is_superuser,
    au.is_active,
    au.is_staff,

    -- Dates

    -- Timestamps
    au.last_login,
    au.date_joined

    -- Semi-structured data

from {{ ref('stg_sorted_public__auth_user') }} as au
