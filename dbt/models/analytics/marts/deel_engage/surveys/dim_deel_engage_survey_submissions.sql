-- dim_deel_engage_survey_submissions

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'engage',
    tags = ['daily', 'engage']
  )
}}

with final as (
    select
        submission_id,
        survey_id,
        assignment_id,
        submitted_by_hris_organization_user_id,
        submitted_date,
        updated_date,
        created_date,
    from {{ ref('stg_deel_hr_suite__survey_submissions') }}
)

select * from final
