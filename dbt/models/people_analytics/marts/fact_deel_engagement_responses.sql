-- fact_deel_engagement_responses
{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'marts',
    tags = ['people'],
    )
}}


with user_table as (
    select
        worker_id,
        work_email,
        preferred_name,
        worker_status,
        contract_type_main,
        contract_country,
        region,
        department,
        legal_entity_name,
        job_title,
        tenure_months,
        is_manager,
        manager_preferred_name,
        manager_work_email
    from
        {{ ref('dim_deel_employees_hris_cleaned') }}
),

im_survey_responses as (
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
    where survey_title ilike '%engagement survey 20%' and survey_title != 'Test Engagement Survey 2025 #1'
),

final as (
    select
        u.worker_id,
        u.work_email,
        u.preferred_name,
        i.survey_title,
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
    from im_survey_responses as i
        inner join user_table as u on i.worker_id = u.worker_id

)

select * from final
