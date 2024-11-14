-- peo_benefit_windows.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'peo',
    tags = ['hourly'],
  )
}}

with final as (

    select
        -- IDs
        peo_benefit_window_id,
        peo_client_id,

        -- Strings
        status,

        -- Numerics

        -- Booleans

        -- Dates
        start_date,
        end_date,
        onboarding_deadline,

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from {{ ref('stg_deel_peo__peo_benefit_windows') }}

)

select *
from final
