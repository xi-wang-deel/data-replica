-- dim_deel_engage_ats_interview_plans

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'engage',
    tags = ['daily', 'ats','engage']
) }}

with final as (
    select
        j.job_interview_plan_id,
        j.interview_plan_id,
        j.organization_id,
        j.workflow_id,
        j.job_id,
        j.deleted_at as job_interview_plan_deleted_at,
        j.created_at as job_interview_plan_created_at,
        ip.title,
        ip.richtext_description,
        ip.created_at as interview_plan_created_at,
        ip.deleted_at as interview_plan_deleted_at,
        ip.status_enum as status
    from {{ ref('stg_deel_ats__job_interview_plans') }} as j
        left join {{ ref('stg_deel_ats__interview_plans') }} as ip
            on j.interview_plan_id = ip.interview_plans_id

)

select *
from final
