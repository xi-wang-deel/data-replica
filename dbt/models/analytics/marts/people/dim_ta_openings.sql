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
        nullif(openings_latest_versions_hc_type, '0') as hc_type,
        nullif(openings_latest_versions_job, '0') as job,
        nullif(openings_latest_versions_head_of_department, '0') as head_of_department,
        nullif(openings_latest_versions_hiring_manager, '0') as hiring_manager,
        nullif(openings_latest_versions_description, '0') as description,
        nullif(openings_status, '0') as status,
        nullif(openings_latest_versions_team, '0') as team,
        nullif(openings_latest_versions_target_hire_month, '0') as target_hire_month,
        nullif(openings_latest_versions_recruiter, '0') as recruiter,

        -- Numerics

        -- Booleans

        -- Dates
        nullif(openings_opened_at::date, '0') as opened_at,

        -- Timestamps
        inserted_at

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets_inhouse_ingestion', 'ashby_general_openings') }}
)

select *
from final
