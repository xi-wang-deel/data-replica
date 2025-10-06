-- dim_ta_jobs.sql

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
        job_postings_application_form_title as application_form_title,
        job_postings_automatically_unpublish as automatically_unpublish,
        job_postings_external_visibility as external_visibility,
        job_postings_internal_visibility as internal_visibility,
        job_postings_jobs_department as department,
        job_postings_jobs_hiring_manager as hiring_manager,
        job_postings_jobs_job_status as job_status,
        job_postings_jobs_openings_latest_versions_headcount_type as headcount_type,
        job_postings_jobs_recruiter as recruiter,
        job_postings_jobs_ta_cost_centers as ta_cost_centers,
        job_postings_primary_locations_name as primary_locations_name,
        job_postings_status as status,
        job_postings_title as title,

        -- Numerics
        job_postings_days_published_since_last_publish::number as days_published_since_last_publish,

        -- Timestamps
        inserted_at as inserted_at,
        job_postings_created_at as created_at,
        job_postings_published_at as published_at,

    from
        {{ source('google_sheets_inhouse_ingestion', 'ashby_jobs') }}
)

select *
from final
