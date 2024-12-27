-- fact_form_builder_answers.sql

{{
  config(
    materialized = 'table',
    unique_key = 'form_answer_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_form_builder',
    tags = ['hourly'],
  )
}}

with id_answers as (
    select
        t.form_answer_id,
        f.value::string as array_value
    from
        {{ ref('stg_deel_form_builder__form_answers') }} as t,
        lateral flatten(input => t.selected_option_ids) as f
    where t.selected_option_ids is not null
),

answers as (
    select
        idsa.form_answer_id,
        listagg(el.title) as answer_values
    from
        id_answers as idsa
        inner join {{ ref('stg_deel_form_builder__form_elements') }} as el
            on idsa.array_value = el.form_element_id
    group by 1
),

final as (
-- the answer is contained in one of all the answer fields, there is not a common field for all of them, that is why we need to coalesce all fields
    select
        answe.form_answer_id,
        answe.form_submission_id,
        answe.form_element_id,
        answe.answer_type,
        answers.form_answer_id is not null as is_dropdown_answer,
        coalesce(
            answers.answer_values,
            answe.answer::varchar,
            answe.selected_option_ids::varchar,
            answe.selected_option_strings::varchar,
            answe.paragraph::varchar,
            answe.paragraph::varchar,
            answe.value::varchar,
            answe.address_country::varchar,
            answe.address_city::varchar,
            answe.address_state::varchar,
            answe.address_street::varchar,
            answe.address_number::varchar,
            answe.address_zip_code::varchar,
            answe.phone_number::varchar,
            answe.email::varchar,
            answe.start_date::varchar,
            answe.end_date::varchar
        ) as answer,
        elements.title as element_name,
        elements.helper as element_helper,
        elements.required as is_element_required,
        elements.position as element_position,
        answe.created_at,
        answe.updated_at

    from {{ ref('stg_deel_form_builder__form_answers') }} as answe
        inner join {{ ref('stg_deel_form_builder__form_elements') }} as elements
            on answe.form_element_id = elements.form_element_id
        left join answers
            on answe.form_answer_id = answers.form_answer_id
)

select *
from final
