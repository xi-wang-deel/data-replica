-- dim_deel_engage_form_submissions.sql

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
        form_submission_id,
        hris_organization_user_id,
        form_id,
        created_at,
        updated_at,
        submitted_at
    from {{ ref('stg_deel_hr_suite__form_submissions') }}

)

select * from final
