-- deel_hr_usage.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['deel_hr', 'hourly']
    )
}}

select
    -- IDs
    snapshot_id,
    organization_id,

    -- Numerics
    offboarding_count,
    hiring_count,
    onboarding_count,
    active_count,

    -- Dates
    snapshot_date

from {{ ref('stg_deel_hr__usage') }}
