-- stg_deel_hr_suite__scorm_registration_progresses

{{
  config(
    materialized = 'view',
    schema = 'deel_hr_suite',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as scorm_registration_progress_id,

        -- IDs
        journey_step_item_id,
        assignment_id,
        external_registration_id,
        hris_organization_user_id,
        external_learner_id,
        external_course_id,

        -- Strings
        course_title,
        course_version_on_remote,

        -- Numerics
        completion_amount,
        scaled_score,
        total_seconds_tracked,

        -- Booleans
        is_completed,
        is_success,

        -- Dates

        -- Timestamps
        _fivetran_synced,
        updated_at,
        last_access_at,
        created_at,
        completed_at,
        first_access_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite', 'scorm_registration_progresses') }}
    where _fivetran_deleted = false
)

select *
from final
