-- im_surveys
{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'information_mart',
    tags = ['people'],
    )
}}


with survey_metrics as (
    select
        s.survey_id,
        count(distinct ss.submission_id) as total_submissions,
        count(distinct ss.submitted_by_hris_organization_user_id) as unique_respondents,
        count(distinct case when ss.submitted_date is not null then ss.submission_id end) as completed_submissions,
        min(ss.submitted_date) as first_response_date,
        max(ss.submitted_date) as last_response_date
    from {{ ref('stg_deel_hr_suite__surveys') }} as s
        left join {{ ref('stg_deel_hr_suite__survey_submissions') }} as ss
            on s.survey_id = ss.survey_id
    where s.organization_id = 3536
    group by s.survey_id
),

final as (
    select
        s.survey_id,
        s.versioned_survey_id,
        s.organization_id,
        s.survey_title,
        s.survey_description,
        s.type_slug as survey_type,
        s.created_date as survey_created_date,
        s.published_date,
        s.published_at,
        s.closed_at as survey_closed_date,
        s.last_edit_at,
        case
            when s.published_date is not null and s.closed_at is null then 'Active'
            when s.published_date is not null and s.closed_at is not null then 'Closed'
            when s.type_slug = 'Template' then 'Template'
            else 'Draft'
        end as survey_status,
        coalesce(sm.total_submissions, 0) as total_submissions,
        coalesce(sm.unique_respondents, 0) as unique_respondents,
        coalesce(sm.completed_submissions, 0) as completed_submissions,
        case
            when sm.total_submissions > 0
                then round((sm.completed_submissions::float / sm.total_submissions::float) * 100, 2)
            else 0
        end as completion_rate_pct,
        sm.first_response_date,
        sm.last_response_date
    from {{ ref('stg_deel_hr_suite__surveys') }} as s
        left join survey_metrics as sm on s.survey_id = sm.survey_id
    where s.organization_id = 3536
)

select * from final
