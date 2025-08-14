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
        trim(replace(replace(replace(question_text, '<span>', ''), '</span>', ''), '.', '')) as question_text,
        selected_option_label,
        selected_option_value,
        rich_text_answer,
        answer_type,
        submitted_date
    from
        {{ ref('im_survey_responses') }}
),

final as (
    select
        u.worker_id,
        u.work_email,
        u.preferred_name,
        i.survey_title,
        i.question_text,
        i.selected_option_label,
        i.selected_option_value,
        i.rich_text_answer,
        i.answer_type,
        i.submitted_date,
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
    where i.survey_title ilike '%engagement survey 20%'
)

select * from final
