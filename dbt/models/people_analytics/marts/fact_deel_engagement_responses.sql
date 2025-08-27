-- fact_deel_engagement_responses
{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'marts',
    tags = ['people'],
    )
}}


with survey_responses_combined as (
    -- 2025 Data
    select
        worker_id,
        'Engagement Survey 2025' as survey_title,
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
    from {{ ref('im_survey_responses') }}
    where survey_title = 'Test Engagement Survey 2025 #2'

    union all

    -- 2023 Data
    select
        worker_id,
        'Engagement Survey 2023' as survey,
        '' as cleaned_question_text,
        question_number,
        question as question_text,
        case
            when answer = '1' then 'Strongly Disagree'
            when answer = '2' then 'Disagree'
            when answer = '3' then 'Neutral'
            when answer = '4' then 'Agree'
            when answer = '5' then 'Strongly Agree'
        end as selected_option_label,
        try_to_number(answer) as selected_option_value,
        case when answer not in ('1', '2', '3', '4', '5') then answer end as rich_text_answer,
        question_type as answer_type,
        submitted_at::date as submitted_date,
        case
            when answer in ('1', '2') then 'Unfavorable'
            when answer = '3' then 'Neutral'
            when answer in ('4', '5') then 'Favorable'
        end as rating_group,
        question_factor as factor
    from {{ ref('stg_deel__engagement_historical_responses') }}
    where
        answer_type = 'Multiple Choice'
        and question_text not in (
            'The products and services Deel provides are as good as, 
or better than, our main competitors',
            'My job performance or performance for services rendered is evaluated fairly',
            'When it is clear that someone is not delivering, we do something about it',
            'When I share my opinion, it is valued',
            'I have seen changes implemented based on past survey results.',
            'Day-to-day decisions demonstrate that quality, improvement and efficiency are top priorities in supporting our customers (internal and external)',
            'The leaders at Deel keep people informed about what is happening',
            'I feel like I belong at Deel.'
        )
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
        cross join (
            select 'Engagement Survey 2025' as survey_title
            union all
            select 'Engagement Survey 2023' as survey_title
        ) as s
    where
        (
            (f.base_date = '2025-08-20' and s.survey_title = 'Engagement Survey 2025')
            or (f.base_date = '2023-06-24' and s.survey_title = 'Engagement Survey 2023')
        )
        and e.worker_status = 'active'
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
        u.manager_work_email,
        u.base_date as snapshot_date
    from user_table as u
        left join survey_responses_combined as i
            on u.worker_id = i.worker_id and u.survey_title = i.survey_title
)

select * from final
