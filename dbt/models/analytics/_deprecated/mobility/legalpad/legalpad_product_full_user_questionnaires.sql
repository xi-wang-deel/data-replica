-- legalpad_product_full_user_questionnaires.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product_legalpad',
    unique_key = 'case_id',
    enabled = false,
    tags = ['legalpad_product']
  )
}}

with customer_answers as (
    select
        users_w_cases.questionnaire_id,
        ca.answer_id,
        ca.case_id,
        ca.form_id,
        users_w_cases.petitioner_id,
        ca.user_id,
        users_w_cases.user_full_name,
        users_w_cases.visa_type,
        ca.parent_id,
        ca.question_id,
        ca.section_id,
        ca.section_name,
        ca.group_name,
        ca.field_name,
        ca.field_type,
        ca.field_value,
        ca.iteration_key,
        ca.field_placeholder,
        ca.is_required,
        ca.is_empty_field_value,
        ca.created_at,
        ca.deleted_at,
        ca.updated_at
    from
        {{ ref("stg_legalpad_product__customeranswer") }} as ca
        inner join {{ ref("int_legalpad_product_users_joined_to_cases") }} as users_w_cases
            on users_w_cases.user_id = ca.user_id
            and users_w_cases.questionnaire_id = ca.case_id
),

join_to_unique_question_spine as (
    select
        -- ids
        {{ dbt_utils.generate_surrogate_key(['case_id', 'answer_id', 'iteration_key', 'unique_question_spine.group_name']) }} as unique_id,
        customer_answers.answer_id,
        customer_answers.case_id,
        customer_answers.form_id,
        customer_answers.questionnaire_id,
        customer_answers.user_id,
        customer_answers.petitioner_id,
        unique_question_spine.parent_id,
        unique_question_spine.section_id,
        unique_question_spine.question_id,

        -- strings
        customer_answers.visa_type,
        customer_answers.user_full_name,
        customer_answers.section_name,
        unique_question_spine.field_name,
        unique_question_spine.field_type,
        unique_question_spine.field_placeholder,
        unique_question_spine.group_name,
        customer_answers.field_value,
        customer_answers.iteration_key,

        -- booleans
        customer_answers.is_required,
        customer_answers.is_empty_field_value,

        -- dates
        customer_answers.created_at,
        customer_answers.deleted_at,
        customer_answers.updated_at
    from
        {{ ref("legalpad_product_unique_question_set") }} as unique_question_spine
        left join customer_answers
            on (
                customer_answers.form_id = unique_question_spine.form_id
                and customer_answers.question_id = unique_question_spine.question_id
                and customer_answers.field_name = unique_question_spine.field_name
                and customer_answers.group_name = unique_question_spine.group_name
                and customer_answers.field_placeholder = unique_question_spine.field_placeholder
            )
)

select distinct *
from join_to_unique_question_spine
where answer_id is not null
