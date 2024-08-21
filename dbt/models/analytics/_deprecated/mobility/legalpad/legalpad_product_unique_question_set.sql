-- legalpad_product_unique_question_set.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product_legalpad',
    unique_key = 'unique_id',
    enabled = false,
    tags = ['legalpad_product']
  )
}}


with unique_question_spine as (
    select distinct
        {{ dbt_utils.generate_surrogate_key(['form_id','question_id', 'field_name', 'field_type', 'field_placeholder',
            'group_name', 'section_id', 'parent_id']) }} as unique_id,
        ca.form_id,
        ca.question_id,
        ca.field_name,
        ca.field_type,
        ca.field_placeholder,
        ca.group_name,
        ca.section_id,
        ca.parent_id
    from
        {{ ref("stg_legalpad_product__customeranswer") }} as ca
    qualify row_number() over (partition by unique_id order by unique_id) = 1
)

select *
from unique_question_spine
