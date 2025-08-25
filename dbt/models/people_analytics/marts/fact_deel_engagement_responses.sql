-- fact_deel_engagement_responses
{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'marts',
    tags = ['people'],
    )
}}


with im_survey_responses as (
    select
        worker_id,
        survey_title,
        trim(replace(replace(replace(question_text, '<span>', ''), '</span>', ''), '.', '')) as cleaned_question_text,
        split_part(cleaned_question_text, ' ', 1)::number as question_number,
        substr(cleaned_question_text, position(' ' in cleaned_question_text) + 1) as question_text,
        selected_option_label,
        selected_option_value,
        rich_text_answer,
        answer_type,
        submitted_date,
        case
            when selected_option_value in (1, 2) then 'Unfavorable'
            when selected_option_value = 3 then 'Neutral'
            when selected_option_value in (4, 5) then 'Favorable'
        end as rating_group,
        case
            when question_number between 1 and 4 then 'Engagement'
            when question_number = 5 then 'Company Confidence'
            when question_number in (6, 7) then 'Leadership'
            when question_number between 8 and 11 then 'Management'
            when question_number in (12, 13) then 'Collaboration & Communication'
            when question_number = 14 then 'Teamwork & Ownership'
            when question_number in (15, 16) then 'Enablement'
            when question_number in (17, 18) then 'Alignment & Involvement'
            when question_number = 19 then 'Work & Life Blend'
            when question_number = 20 then 'Connection'
            when question_number = 21 then 'Feedback & Recognition'
            when question_number in (22, 23) then 'Learning & Development'
            when question_number = 24 then 'Voice'
            when question_number = 25 then 'Action'
            when question_number in (26, 27) then 'Comments'
        end as factor
    from
        {{ ref('im_survey_responses') }}
    where survey_title ilike '%engagement survey 20%' and survey_title != 'Test Engagement Survey 2025 #1' -- (will be changed when engagement is released)
),

surveys as (
    select distinct survey_title
    from im_survey_responses
),

user_table as (
    select
        f.base_date,
        f.worker_id,
        f.work_email,
        f.preferred_name,
        e.worker_status,
        f.contract_type_main,
        f.contract_country,
        f.region,
        f.department,
        f.legal_entity_name,
        f.job_title,
        e.tenure_months,
        f.is_manager,
        f.manager_preferred_name,
        f.manager_work_email,
        s.survey_title
    from {{ ref('fact_workers_daily_activity') }} as f
        inner join {{ ref('dim_deel_employees_hris_cleaned') }} as e
            on f.worker_id = e.worker_id
        cross join surveys as s
    where f.base_date = '2025-08-20' and e.worker_status = 'active' -- Fixed date based on Engagement start date - N days (will be changed when engagement is released)
    qualify row_number() over (partition by f.worker_id, s.survey_title order by e.contract_start_date desc) = 1
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['u.worker_id', 'u.survey_title', 'i.question_number']) }} as unique_key,
        u.worker_id,
        u.work_email,
        u.preferred_name,
        u.survey_title,
        max(not coalesce(i.question_text is null, false)) over (partition by u.worker_id, u.survey_title) as is_survey_completed,
        i.question_text,
        i.question_number,
        i.selected_option_label,
        i.selected_option_value,
        i.rich_text_answer,
        i.answer_type,
        i.submitted_date,
        i.rating_group,
        i.factor,
        u.worker_status,
        u.contract_type_main,
        u.contract_country,
        u.region,
        u.department,
        u.legal_entity_name,
        u.job_title,
        u.tenure_months,
        u.is_manager,
        u.manager_preferred_name,
        u.manager_work_email
    from user_table as u
        left join im_survey_responses as i
            on u.worker_id = i.worker_id and u.survey_title = i.survey_title
)

select * from final
