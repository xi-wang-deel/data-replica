-- fact_mass_edit_usage.sql

{{
  config(
    materialized = 'table',
    unique_key = 'termination_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        mass_edit_request_id,
        organization_id,
        requester_profile_id,

        -- Strings

        -- Numerics
        number_of_workers,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at

        -- Semi-structured data

    from
        {{ ref('stg_deel_hr__mass_edit_requests') }}
)

select *
from final
