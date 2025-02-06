-- stg_ashby_deel__opening_version_jobs

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'ashby_deel',
    tags = ['people', 'ashby']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        organization_id,
        opening_version_jobs_id,
        job_id,
        opening_version_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        opening_version_jobs_updated_at,
        opening_version_jobs_created_at

        -- Semi-structured data

        -- Other

    from {{ source('shares', 'opening_version_jobs') }}
)

select *
from final
