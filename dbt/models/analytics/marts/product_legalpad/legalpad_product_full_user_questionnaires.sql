-- legalpad_product_full_user_questionnaires.sql

{{
  config(
    materialized = 'table',
    schema = 'product_legalpad',
    unique_key = 'comment_id',
    tags = ['legalpad']
  )
}}

with users_w_cases as (
    select
        int_legalpad_product_users_joined_to_cases.user_id,
        int_legalpad_product_users_joined_to_cases.user_full_name,
        int_legalpad_product_users_joined_to_cases.case_id,
        int_legalpad_product_users_joined_to_cases.visa_type,
        int_legalpad_product_users_joined_to_cases.form_id,
        int_legalpad_product_users_joined_to_cases.petitioner_id
    from
        {{ ref("int_legalpad_product_users_joined_to_cases") }}
    where user_full_name not in {{ var("test_users") }}
),

unique_question_spine as (
    select distinct
        stg_legalpad_product__customeranswer.form_id,
        stg_legalpad_product__customeranswer.question_id,
        stg_legalpad_product__customeranswer.field_name,
        stg_legalpad_product__customeranswer.field_type,
        stg_legalpad_product__customeranswer.field_placeholder,
        stg_legalpad_product__customeranswer.group_name,
        stg_legalpad_product__customeranswer.section_id,
        stg_legalpad_product__customeranswer.parent_id
    from
        {{ ref("stg_legalpad_product__customeranswer") }}
    order by section_id asc, question_id asc
),

customer_answers as (
    select
        stg_legalpad_product__customeranswer.answer_id,
        stg_legalpad_product__customeranswer.case_id,
        stg_legalpad_product__customeranswer.form_id,
        users_w_cases.petitioner_id,
        stg_legalpad_product__customeranswer.user_id,
        users_w_cases.user_full_name,
        users_w_cases.visa_type,
        stg_legalpad_product__customeranswer.parent_id,
        stg_legalpad_product__customeranswer.question_id,
        stg_legalpad_product__customeranswer.section_id,
        case
            when stg_legalpad_product__customeranswer.section_id = 1
                then 'Personal Information'
            when stg_legalpad_product__customeranswer.section_id = 2
                then 'Extraordinary Ability'
            when stg_legalpad_product__customeranswer.section_id = 3
                then 'Employment Information'
            when stg_legalpad_product__customeranswer.section_id = 4
                then 'Company Information'
        end as section_name,
        stg_legalpad_product__customeranswer.group_name,
        stg_legalpad_product__customeranswer.field_name,
        stg_legalpad_product__customeranswer.field_type,
        stg_legalpad_product__customeranswer.field_value,
        stg_legalpad_product__customeranswer.iteration_key,
        stg_legalpad_product__customeranswer.field_placeholder,
        stg_legalpad_product__customeranswer.is_required,
        case
            when stg_legalpad_product__customeranswer.field_value is null
                then 1
            else 0
        end as is_empty_field_value,
        stg_legalpad_product__customeranswer.created_at,
        stg_legalpad_product__customeranswer.deleted_at,
        stg_legalpad_product__customeranswer.updated_at
    from
        {{ ref("stg_legalpad_product__customeranswer") }}
        inner join users_w_cases
            on users_w_cases.user_id = stg_legalpad_product__customeranswer.user_id
            and users_w_cases.case_id = stg_legalpad_product__customeranswer.case_id
),

join_to_unique_question_spine as (
    select
        -- ids
        customer_answers.answer_id,
        customer_answers.case_id,
        customer_answers.form_id,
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
        unique_question_spine
        left join customer_answers
            on (
                customer_answers.form_id = unique_question_spine.form_id
                and customer_answers.question_id = unique_question_spine.question_id
                and customer_answers.field_name = unique_question_spine.field_name
            )
)

select *
from join_to_unique_question_spine
order by case_id, section_id, question_id
