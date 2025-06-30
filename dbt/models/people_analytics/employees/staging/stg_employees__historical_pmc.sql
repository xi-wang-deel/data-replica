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
        worker_id::number as worker_id,

        -- Strings
        work_email,

        -- Numerics
        nullif(q1_2024_performance_rating, '')::number as q_1_2024_performance_rating,
        nullif(q2_2024_performance_rating, '')::number as q_2_2024_performance_rating,
        nullif(q3_2024_performance_rating, '')::number as q_3_2024_performance_rating,
        nullif(q4_2024_performance_rating, '')::number as q_4_2024_performance_rating,
        nullif(q1_2025_performance_rating, '')::number as q_1_2025_performance_rating,

        -- Booleans

        -- Dates

        -- Timestamps
        inserted_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets_inhouse_ingestion', 'historical_pmc') }}
)

select *
from final
