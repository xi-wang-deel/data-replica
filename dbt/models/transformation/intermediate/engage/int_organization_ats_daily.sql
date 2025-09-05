-- int_organization_ats_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'engage',
    tags = ['daily', 'engage']
  )
}}

with

organization_feature_periods as (
    select
        f.organization_id,
        d.slug as feature_slug,
        f.created_at::date as enabled_at_date,
        coalesce(f.deleted_at::date, '9999-12-31'::date) as disabled_at_date
    from {{ ref('stg_deel_ats__organization_features') }} as f
        inner join {{ ref('stg_deel_ats__features') }} as d
            on f.feature_id = d.features_id
    where
        f.organization_id is not null
),

organization_first_activation as (
    select
        organization_id,
        min(enabled_at_date) as first_activation_date
    from organization_feature_periods
    group by all
),

organization_date_spine as (
    select
        d.date as reporting_date,
        ofa.organization_id
    from {{ ref('int_date') }} as d
        inner join organization_first_activation as ofa
            on d.date >= ofa.first_activation_date
    where d.date >= '2025-01-01' and d.date <= current_date()
),

daily_feature_flags as (
    select
        spine.reporting_date,
        spine.organization_id,
        periods.feature_slug,
        coalesce(spine.reporting_date >= periods.enabled_at_date and spine.reporting_date < periods.disabled_at_date, false)
            as is_feature_enabled_on_date
    from organization_date_spine as spine
        left join organization_feature_periods as periods
            on spine.organization_id = periods.organization_id
),

final_model as (
    select
        reporting_date,
        organization_id,

        max(case when feature_slug = 'ats_base' then is_feature_enabled_on_date else false end) as is_ats_base_enabled,
        max(case when feature_slug = 'offer_email_customization' then is_feature_enabled_on_date else false end)
            as is_offer_email_customization_enabled,
        max(case when feature_slug = 'interview_scheduling' then is_feature_enabled_on_date else false end) as is_interview_scheduling_enabled,
        max(case when feature_slug = 'email_integration' then is_feature_enabled_on_date else false end) as is_email_integration_enabled,

        max(is_feature_enabled_on_date) as is_any_ats_feature_enabled

    from daily_feature_flags
    group by all
),

daily_job_creation as (
    select
        created_at::date as reporting_date,
        organization_id,
        count(distinct jobs_id) as count_jobs_created
    from {{ ref('stg_deel_ats__jobs') }}
    where deleted_at is null
    group by all
),

daily_candidate_creation as (
    select
        created_at::date as reporting_date,
        organization_id,
        count(distinct candidates_id) as count_candidates_created
    from {{ ref('stg_deel_ats__candidates') }}
    where deleted_at is null
    group by all
),

daily_candidate_emails_sent as (
    select
        sent_at::date as reporting_date,
        organization_id,
        count(distinct sent_candidate_emails_id) as count_candidate_emails_sent
    from {{ ref('stg_deel_ats__sent_candidate_emails') }}
    where deleted_at is null
    group by all
),

daily_job_postings_creation as (
    select
        created_at::date as reporting_date,
        organization_id,
        count(distinct job_postings_id) as count_job_postings_created
    from {{ ref('stg_deel_ats__job_postings') }}
    where deleted_at is null
    group by all
),

daily_job_postings_publications as (
    select
        created_at::date as reporting_date,
        organization_id,
        count(distinct job_posting_publications_id) as count_job_postings_publications
    from {{ ref('stg_deel_ats__job_posting_publications') }}
    group by all
),

daily_linkedin_job_boards_created as (
    select
        created_at::date as reporting_date,
        organization_id,
        count(distinct job_board_id) as count_linkedin_job_boards_created
    from {{ ref('stg_deel_ats__job_boards') }}
    where type_enum = 'LINKEDIN'
    group by all
),

daily_external_career_pages_creation as (
    select
        created_at::date as reporting_date,
        organization_id,
        count(distinct job_board_id) as count_external_career_pages_created
    from {{ ref('stg_deel_ats__job_boards') }}
    where type_enum = 'EXTERNAL_CAREER_PAGE'
    group by all
),

daily_application_activities as (
    select
        app.created_at::date as reporting_date,
        app.organization_id,
        count(distinct case when act.type_slug = 'application_evaluation' then app.application_activities_id end) as count_application_evaluations,
        count(distinct case when act.type_slug = 'interview_scheduling' then app.application_activities_id end) as count_interviews_scheduled
    from {{ ref('stg_deel_ats__application_activities') }} as app
        left join {{ ref('stg_deel_ats__activities') }} as act
            on app.activity_id = act.activity_id
    group by all
),

daily_interview_plans_created as (
    select
        created_at::date as reporting_date,
        organization_id,
        count(distinct interview_plans_id) as count_interview_plans_created
    from {{ ref('stg_deel_ats__interview_plans') }}
    where deleted_at is null
    group by all
),

daily_candidate_stage_changes as (
    select
        created_at::date as reporting_date,
        organization_id,
        count(distinct application_id) as count_candidate_stage_changes
    from {{ ref('stg_deel_ats__application_interview_plan_stages') }}
    where deleted_at is null
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['fm.reporting_date', 'org.organization_id']) }} as unique_key,
        fm.reporting_date,
        org.organization_id,
        fm.is_ats_base_enabled,
        fm.is_offer_email_customization_enabled,
        fm.is_interview_scheduling_enabled,
        fm.is_email_integration_enabled,
        fm.is_any_ats_feature_enabled,
        coalesce(djc.count_jobs_created, 0) as count_jobs_created,
        coalesce(dcc.count_candidates_created, 0) as count_candidates_created,
        coalesce(dces.count_candidate_emails_sent, 0) as count_candidate_emails_sent,
        coalesce(djpc.count_job_postings_created, 0) as count_job_postings_created,
        coalesce(djpp.count_job_postings_publications, 0) as count_job_postings_publications,
        coalesce(dljbc.count_linkedin_job_boards_created, 0) as count_linkedin_job_boards_created,
        coalesce(decpc.count_external_career_pages_created, 0) as count_external_career_pages_created,
        coalesce(daa.count_application_evaluations, 0) as count_application_evaluations,
        coalesce(daa.count_interviews_scheduled, 0) as count_interviews_scheduled,
        coalesce(dipc.count_interview_plans_created, 0) as count_interview_plans_created,
        coalesce(dcsc.count_candidate_stage_changes, 0) as count_candidate_stage_changes
    from final_model as fm
        inner join {{ ref('base_organization') }} as org
            on fm.organization_id = org.organization_uuid
        left join daily_job_creation as djc
            on
                fm.reporting_date = djc.reporting_date
                and fm.organization_id = djc.organization_id
        left join daily_candidate_creation as dcc
            on
                fm.reporting_date = dcc.reporting_date
                and fm.organization_id = dcc.organization_id
        left join daily_candidate_emails_sent as dces
            on
                fm.reporting_date = dces.reporting_date
                and fm.organization_id = dces.organization_id
        left join daily_job_postings_creation as djpc
            on
                fm.reporting_date = djpc.reporting_date
                and fm.organization_id = djpc.organization_id
        left join daily_job_postings_publications as djpp
            on
                fm.reporting_date = djpp.reporting_date
                and fm.organization_id = djpp.organization_id
        left join daily_linkedin_job_boards_created as dljbc
            on
                fm.reporting_date = dljbc.reporting_date
                and fm.organization_id = dljbc.organization_id
        left join daily_external_career_pages_creation as decpc
            on
                fm.reporting_date = decpc.reporting_date
                and fm.organization_id = decpc.organization_id
        left join daily_application_activities as daa
            on
                fm.reporting_date = daa.reporting_date
                and fm.organization_id = daa.organization_id
        left join daily_interview_plans_created as dipc
            on
                fm.reporting_date = dipc.reporting_date
                and fm.organization_id = dipc.organization_id
        left join daily_candidate_stage_changes as dcsc
            on
                fm.reporting_date = dcsc.reporting_date
                and fm.organization_id = dcsc.organization_id
)

select * from final
