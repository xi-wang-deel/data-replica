-- dim_ta_stage.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_internal',
    tags = ['daily']
  )
}}


with final as (
    select
        -- Strings
        job_considerations_candidate as candidate,
        job_considerations_candidates_source as candidates_source,
        job_considerations_current_interview_stage_name as current_interview_stage_name,
        job_considerations_hiring_manager as hiring_manager,
        job_considerations_job as job,
        job_considerations_jobs_job_status as job_status,
        job_considerations_jobs_openings_latest_versions_opening_id as opening_id,
        job_considerations_jobs_team as team,
        job_considerations_recruiter as recruiter,
        job_considerations_ta_cost_centers as ta_cost_centers,

        -- Numerics
        max(job_considerations_days_in_current_interview_stage::number) as days_in_current_interview_stage,

        -- Timestamps
        inserted_at

    from {{ source('google_sheets_inhouse_ingestion', 'ashby_applications') }}
    group by all
)

select *
from final
