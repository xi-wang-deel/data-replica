-- stg_ashby_deel__interviews_schedule

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'ashby_deel',
    tags = ['people, ashby']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        application_id,
        process_instance_id,
        schedule_master_template_id,
        imported_id,
        organization_id,
        interview_schedule_id,
        candidate_timezone,
        interview_stage_id,
        availability_provided,

        -- Strings
        process_status,
        external_rsvp_status,
        primary_timezone,

        -- Numerics

        -- Booleans
        needs_reschedule as is_reschedule_needed,
        availability_requested as was_availability_requested,
        interview_schedule_is_completed as is_interview_schedule_completed,
        interview_scheduled as is_interview_scheduled,
        has_declined_internal_rsvps,
        is_ad_hoc_schedule,
        has_pending_internal_rsvps,

        -- Dates

        -- Timestamps
        interview_schedule_created_at,
        interview_schedule_updated_at,
        process_status_due_at,

        -- Semi-structured data
        external_invites,
        current_auto_schedule_request,
        schedule_template

        -- Other

    from {{ source('shares', 'interview_schedule') }}
)

select *
from final
