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
        completion_amount::number as completion_amount,
        scaled_score::number as scaled_score,
        total_seconds_tracked::number as total_seconds_tracked,

        -- Booleans
        is_completed,
        is_success,

        -- Dates

        -- Timestamps
        _record_merged_at::timestamp_tz as _fivetran_synced,
        updated_at::timestamp_tz as updated_at,
        last_access_at::timestamp_tz as last_access_at,
        created_at::timestamp_tz as created_at,
        completed_at::timestamp_tz as completed_at,
        first_access_at::timestamp_tz as first_access_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite_stream', 'scorm_registration_progresses') }}
    where "_meta/op" != 'd'
)

select *
from final
