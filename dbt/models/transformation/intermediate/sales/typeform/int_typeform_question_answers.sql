-- int_typeform_question_answers.sql

{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['daily']
) }}

with questions as (
    select
        *,
        iff(
            question_choice_id is not null, question_choice_id, question_id
        ) as id_for_join -- this is used to allow for 1 join to the answers table
    from {{ ref('int_typeform_questions') }}
),

answers as (
    select * from {{ ref('stg_typeform_deel__api_data') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['q.unique_key', 'a.unique_record_id']) }} as unique_key,
        a.survey_id as response_id,
        q.survey_id,
        q.survey_title,
        q.question_id,
        q.question_title,
        q.question_choice_id,
        q.question_choice_title,
        case
            when q.question_id = '3IN4DhYymEod' then regexp_replace(array_max(value:labels), '[^0-9]', '')
            else coalesce(value:label, answer_value)
        end as question_answer
    from questions as q

        inner join answers as a
            on q.id_for_join = a.question_id
)

select * from final
