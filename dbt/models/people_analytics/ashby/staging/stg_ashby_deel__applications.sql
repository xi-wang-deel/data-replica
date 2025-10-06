-- stg_ashby_deel__applications.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'ashby_deel',
    tags = ['people','ashby']
  )
}}

with final as (
    select
        -- IDs
        application_id,
        organization_id,
        job_id,
        candidate_id,
        interview_plan_id,
        current_interview_stage_id,
        process_instance_id,
        source_id,
        archive_reason_id,
        resume_id,
        applied_via_posting_id,
        imported_id,
        last_active_interview_stage_id,

        -- Strings
        application_status,
        process_status,
        credited_to,

        -- Numerics
        submission_recaptcha_score,

        -- Timestamps
        application_created_at,
        application_updated_at,
        process_status_due_at,
        last_activity_at,

        -- Semi-structured data
        custom_fields
    from
        {{ source('shares', 'application') }}
)

select *
from final
