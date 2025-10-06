-- im_survey_responses
{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'information_mart',
    tags = ['people'],
    )
}}


with user_table as (
    select
        ou.hris_profile_id,
        ou.hris_organization_user_id,
        ou.organization_id,
        e.worker_id
    from
        {{ ref('stg_deel_public__hris_organization_users') }} as ou
        left join {{ ref('dim_deel_employees_hris_cleaned') }} as e on ou.hris_profile_id = e.hris_profile_id
    where
        ou.organization_id = 3536
        and ou.hris_profile_id is not null
),

answer_option_answers as (
    select
        aoa.answer_id,
        ao.label as selected_option_label,
        ao.value as selected_option_value,
        aoa.created_at as answer_created_at
    from {{ ref('stg_deel_hr_suite__answer_option_answers') }} as aoa
        inner join {{ ref('stg_deel_hr_suite__answer_options') }} as ao on aoa.answer_option_id = ao.answer_option_id
    qualify row_number() over (partition by aoa.answer_id order by aoa.created_at desc) = 1
),

user_answers_with_options as (
    select
        ass.scopeable_id as answer_survey_id,
        a.answer_id,
        a.hris_organization_user_id as user_id,
        a.question_id,
        q.text as question_text,
        regexp_replace(a.rich_text_answer, '<[^>]*>', '') as rich_text_answer,
        ao.selected_option_label,
        ao.selected_option_value,
        ao.answer_created_at,
        ut.worker_id
    from {{ ref('stg_deel_hr_suite__answers') }} as a
        inner join {{ ref('stg_deel_hr_suite__answer_scopes') }} as ass
            on a.answer_id = ass.answer_id
        inner join {{ ref('stg_deel_hr_suite__questions') }} as q on a.question_id = q.question_id
        left join answer_option_answers as ao on a.answer_id = ao.answer_id
        left join user_table as ut on a.hris_organization_user_id = ut.hris_organization_user_id
    where
        ass.scopeable_type = 'Survey'
        and q.organization_id = 3536
),

user_survey_sessions as (
    select
        ss.submission_id,
        ss.survey_id,
        s.survey_title,
        ss.submitted_by_hris_organization_user_id as user_id,
        ss.submitted_date,
        ss.assignment_id
    from
        {{ ref('stg_deel_hr_suite__survey_submissions') }} as ss
        inner join {{ ref('stg_deel_hr_suite__surveys') }} as s on ss.survey_id = s.survey_id
    where
        s.organization_id = 3536
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key (['worker_id', 'submission_id', 'survey_id', 'answer_id', 'question_id']) }} as unique_key,
        ua.worker_id,
        uss.survey_id,
        uss.survey_title,
        uss.submission_id,
        ua.answer_id,
        ua.question_id,
        ua.question_text,
        ua.rich_text_answer,
        ua.selected_option_label,
        ua.selected_option_value,
        uss.user_id as respondent_user_id,
        uss.assignment_id,
        ua.answer_created_at,
        uss.submitted_date,
        case
            when
                ua.rich_text_answer is not null
                and trim(ua.rich_text_answer) != '' then 'Text Response'
            when ua.selected_option_label is not null then 'Multiple Choice'
            else 'No Response'
        end as answer_type,
        case
            when ua.rich_text_answer is not null then length(ua.rich_text_answer)
            else 0
        end as response_length
    from
        user_survey_sessions as uss
        inner join user_answers_with_options
            as ua on uss.survey_id = ua.answer_survey_id
        and uss.user_id = ua.user_id
    qualify
        row_number()
            over (partition by ua.worker_id, uss.submission_id, uss.survey_id, ua.answer_id, ua.question_id order by ua.answer_created_at desc)
        = 1
)

select * from final
