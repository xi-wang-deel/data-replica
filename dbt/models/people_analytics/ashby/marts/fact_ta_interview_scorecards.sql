-- fact_ta_interview_scorecards.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'recruiting',
    tags = ['people','ashby']
  )
}}


with final as (
    select distinct
        -- Strings
        interviewer_participations_feedback_forms_feedback_form_title as feedback_form_title,
        interviewer_participations_feedback_forms_job_considerations_outcome as outcome,
        interviewer_participations_feedback_forms_job_considerations_outcome_with_archive_reason as outcome_with_archive_reason,
        interviewer_participations_has_completed_feedback as has_completed_feedback,
        interviewer_participations_interviewer as interviewer,
        interviewer_participations_interviewers_job_title as interviewers_job_title,
        interviewer_participations_interviews_job_considerations_candidates_name as candidates_name,
        interviewer_participations_interviews_job_considerations_jobs_job as job,
        interviewer_participations_interviews_scheduled_in_stage_group as interviews_scheduled_in_stage_group,

        -- Numerics
        interviewer_participations_feedback_forms_overall_recommendation::number as overall_recommendation,

        -- Timestamps
        interviewer_participations_feedback_forms_submitted_at::timestamp as submitted_at,
        inserted_at

    from
        {{ source('google_sheets_inhouse_ingestion', 'ashby_interview_scorecards') }}
)

select *
from final
