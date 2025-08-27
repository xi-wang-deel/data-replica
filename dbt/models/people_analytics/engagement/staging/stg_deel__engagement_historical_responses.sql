-- stg_deel__engagement_historical_responses

{{
  config(
    materialized = 'view',
  database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'engagement',
    tags = ['people']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        employee_id as worker_id,

        -- Strings
        question,
        question_factor,
        question_type,
        answer,

        -- Numerics
        question_number::number as question_number,
        _row,

        -- Booleans

        -- Dates

        -- Timestamps
        submitted_at,
        inserted_at

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets_inhouse_ingestion', 'historical_engagement_scores') }}
)

select *
from final
