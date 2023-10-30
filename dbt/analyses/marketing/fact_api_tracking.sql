{{
  config(
    materialized = 'incremental',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'revenue',
    unique_key = 'unique_record_id',
    on_schema_change = "sync_all_columns",
    tags = ['hourly', 'revenue']
  )
}}

select
    -- IDs
    unique_record_id,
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
