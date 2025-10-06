-- fact_ta_stage_progression.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_internal',
    tags = ['daily']
  )
}}


with final as (
    select
        -- Strings
        interview_plan,
        segments,
        stage,

        -- Numerics
        median_days_in_process::float as median_days_in_process,

        -- Timestamps
        inserted_at

    from
        {{ source('google_sheets_inhouse_ingestion', 'ashby_stage_progression') }}
)

select *
from final
