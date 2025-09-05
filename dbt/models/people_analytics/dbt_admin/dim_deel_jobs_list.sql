-- dim_deel_jobs_list.sql

{{
    config(
        materialized = 'view',
        database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
        schema = 'admin',
        tags = ['people'],
        enabled = false
    )
}}


with final as (
    select
        sub_department,
        department,
        job_profile,
        job_family_group,
        -- job_family,
        job_title
    from {{ source('google_sheets_inhouse_ingestion', 'deel_jobs_list') }}
)

select * from final
