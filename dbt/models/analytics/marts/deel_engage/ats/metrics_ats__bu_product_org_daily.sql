-- metrics_ats__bu_product_org_daily.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'engage',
    unique_key = 'unique_key',
    tags = ['daily', 'ats']
  )
}}

with final as (
    select
        -- All columns are passed through from the intermediate model
        unique_key,
        reporting_date,
        organization_id,

        -- Feature Flags
        is_ats_base_enabled,
        is_offer_email_customization_enabled,
        is_interview_scheduling_enabled,
        is_email_integration_enabled,
        is_any_ats_feature_enabled,

        -- Activity Metrics
        count_jobs_created,
        count_candidates_created,
        count_candidate_emails_sent,
        count_job_postings_created,
        count_job_postings_publications,
        count_linkedin_job_boards_created,
        count_external_career_pages_created,
        count_application_evaluations,
        count_interviews_scheduled,
        count_interview_plans_created,
        count_candidate_stage_changes

    from {{ ref('int_organization_ats_daily') }}
)

select * from final
