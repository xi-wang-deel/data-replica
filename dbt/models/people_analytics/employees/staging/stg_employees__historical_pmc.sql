-- stg_employees__historical_pmc

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'employees',
    tags = ['people']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        worker_id,

        -- Strings
        work_email,

        -- Numerics
        q_1_2024_performance_rating,
        q_2_2024_performance_rating,
        q_3_2024_performance_rating,
        q_4_2024_performance_rating,
        q_1_2025_performance_rating,

        -- Booleans

        -- Dates

        -- Timestamps
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets', 'historical_pmc') }}
)

select *
from final
