{{
  config(
    materialized = 'incremental',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'revenue',
    tags = ['hourly', 'revenue']
  )
}}

select
    -- IDs
    profile_id,

    -- Strings
    partner_name,
    name,
    email,
    country,
    job_title,
    action,
    -- Numerics

    -- Booleans

    -- Dates

    -- Timestamps
    created_at

    -- JSON

from {{ ref('int_api_tracking') }}
