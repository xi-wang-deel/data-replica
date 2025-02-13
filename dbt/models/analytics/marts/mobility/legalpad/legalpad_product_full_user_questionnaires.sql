-- legalpad_product_full_user_questionnaires.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'unique_id',
    tags = ['legalpad_product']
  )
}}

with customer_answers as (
    select
        {{ dbt_utils.generate_surrogate_key(['ca.case_id', 'ca.answer_id', 'ca.iteration_key', 'ca.group_name']) }} as unique_id,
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
        {{ ref('stg_legalpad_product__customeranswer') }} as ca
        left join {{ ref('int_legalpad_product_users_joined_to_cases') }} as users_w_cases
            on
                ca.user_id = users_w_cases.user_id
                and ca.case_id = users_w_cases.questionnaire_id
),

final as (
    select distinct *
    from customer_answers
    where answer_id is not null
)

select *
from final
