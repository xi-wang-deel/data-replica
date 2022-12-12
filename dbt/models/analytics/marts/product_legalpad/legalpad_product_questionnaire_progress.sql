-- legalpad_product_questionnaire_progress.sql

{{
  config(
    materialized = 'table',
    schema = 'product_legalpad',
    unique_key = 'case_id',
    tags = ['legalpad']
  )
}}

with ca_count as (
    select
        stg_legalpad_product__customeranswer.form_id,
        stg_legalpad_product__customeranswer.case_id,
        stg_legalpad_product__customeranswer.section_id,
        count(*) as num_filled
    from
        {{ ref("stg_legalpad_product__customeranswer") }}
    where
        stg_legalpad_product__customeranswer.field_value is not null
    group by stg_legalpad_product__customeranswer.form_id, stg_legalpad_product__customeranswer.case_id, stg_legalpad_product__customeranswer.section_id
    order by stg_legalpad_product__customeranswer.form_id, stg_legalpad_product__customeranswer.case_id asc, stg_legalpad_product__customeranswer.section_id asc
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
    order by stg_legalpad_product__customeranswer.section_id, stg_legalpad_product__customeranswer.question_id asc
),

total_field_count as (
    select
        unique_question_spine.form_id,
        unique_question_spine.section_id,
        count(*) as num_fields
    from
        unique_question_spine
    group by unique_question_spine.form_id, unique_question_spine.section_id
    order by unique_question_spine.form_id, unique_question_spine.section_id asc
)

select
    ca_count.case_id,
    total_field_count.section_id,
    ca_count.num_filled,
    total_field_count.num_fields,
    round((ca_count.num_filled / total_field_count.num_fields), 3) as percent_filled
from
    total_field_count
    left join ca_count
        on ca_count.form_id = total_field_count.form_id
            and ca_count.section_id = total_field_count.section_id
