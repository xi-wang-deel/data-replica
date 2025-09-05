-- dim_ta_openings.sql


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
        -- Primary Key

        -- IDs
        openings_latest_versions_opening_id as opening_id,

        -- Strings
        openings_latest_versions_hc_type as hc_type,
        openings_latest_versions_job as job,
        openings_latest_versions_head_of_department as head_of_department,
        openings_latest_versions_hiring_manager as hiring_manager,
        openings_latest_versions_description as description,
        openings_status as status,
        openings_latest_versions_team as team,
        openings_latest_versions_target_hire_month as target_hire_month,
        openings_latest_versions_recruiter as recruiter,

        -- Numerics

        -- Booleans

        -- Dates
        openings_latest_versions_jobs_opened_at::date as jobs_opened_at,
        openings_opened_at::date as opened_at,

        -- Timestamps
        inserted_at

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets_inhouse_ingestion', 'ashby_general_openings') }}
)

select *
from final
