-- fact_deel_engage_ats_applications

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'engage',
    tags = ['daily', 'ats','engage']
) }}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['a.applications_id', 'a.candidate_id', 'aa.application_activities_id']) }} as unique_key,
        a.applications_id as application_id,
        a.candidate_id,
        aa.application_activities_id,
        aa.title,
        aa.application_interview_plan_stage_id,
        aa.activity_id,
        aa.activity_source_id,
        aa.created_at as application_activity_created_at,
        a.job_posting_id,
        a.created_at,
        a.deleted_at,
        a.current_application_interview_plan_stage_id,
        a.job_id,
        a.job_employment_type_id,
        a.application_form_form_builder_form_submission_id,
        a.hired_at,
        a.archivation_reason_id,
        c.created_at as candidate_created_at,
        c.deleted_at as candidate_deleted_at
    from {{ ref('stg_deel_ats__applications') }} as a
        left join {{ ref('stg_deel_ats__application_activities') }} as aa
            on aa.application_id = a.applications_id
        left join {{ ref('stg_deel_ats__candidates') }} as c
            on a.candidate_id = c.candidates_id
)

select *
from final
