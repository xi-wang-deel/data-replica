-- fact_ta_pipelines.sql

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
        stage,

        -- Numerics
        regexp_replace(count, '[^0-9]', '')::number as count,

        -- Dates
        job_considerations_started_at as started_date,

        -- Timestamps
        inserted_at

    from
        {{ source('google_sheets_inhouse_ingestion', 'ashby_pipeline') }}
)

select *
from final
