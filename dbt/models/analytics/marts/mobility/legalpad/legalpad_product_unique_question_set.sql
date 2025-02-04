-- legalpad_product_unique_question_set.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'unique_id',
    tags = ['legalpad_product']
  )
}}


with final as (
    select distinct
        {{ dbt_utils.generate_surrogate_key(['form_id','question_id', 'field_name', 'field_type', 'field_placeholder',
            'group_name', 'section_id', 'parent_id']) }} as unique_id,
        form_id,
        question_id,
        field_name,
        field_type,
        field_placeholder,
        group_name,
        section_id,
        parent_id
    from
        {{ ref('stg_legalpad_product__customeranswer') }}
    qualify row_number() over (partition by unique_id order by unique_id) = 1
)

select *
from final
