-- dim_deel_engage_ats_jobs

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'engage',
    tags = ['daily', 'ats','engage']
) }}

with final as (
    select
        et.job_employment_type_id,
        et.employment_type_id,
        et.name,
        et.job_employment_type_created_at,
        et.employment_type_created_at,
        et.job_id,
        j.closure_reason_id,
        j.approval_rule_id,
        j.current_compensation_id,
        j.created_by_hris_organization_user_id,
        j.updated_by_hris_organization_user_id,
        j.organization_id,
        j.approval_request_id,
        j.title,
        j.status_enum,
        j.richtext_description,
        j.created_at as job_created_at,
        j.deleted_at as job_deleted_at
    from {{ ref('int_deel_engage_ats_employment_types') }} as et
        left join {{ ref('stg_deel_ats__jobs') }} as j
            on et.job_id = j.jobs_id

)

select *
from final
