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
        me.mass_edit_request_id,
        me.organization_id,
        me.requester_profile_id,

        -- Strings

        -- Numerics
        me.number_of_workers,

        -- Booleans

        -- Dates

        -- Timestamps
        me.created_at

        -- Semi-structured data

    from
        {{ ref('stg_deel_hr__mass_edit_requests') }} as me
)

select *
from final