-- dim_deel_org_chart_relationships.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_internal',
    tags = ['daily']
) }}

with final as (
    select
        engage_org_profile_id,
        slack_user_id,
        deel_work_email,
        name,
        job_title,
        department,
        manager_deel_work_email,
        manager_name,
        manager_job_title,
        manager_department,
        work_relationship
    from {{ ref('int_deel_hr_deel_org_chart') }}
    where is_slack_user_deactivated = false
    --where deel_work_email is not null
)

select *
from final
