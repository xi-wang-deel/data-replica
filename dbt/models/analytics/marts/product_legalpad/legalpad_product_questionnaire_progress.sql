-- legalpad_product_questionnaire_progress.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product_legalpad',
    unique_key = 'case_id',
    tags = ['legalpad_product']
  )
}}

-- To do
    -- can I do all of this in looker?
    -- the thing I don't think I can do is the unique question spine
    -- should I materialize that int file in a mart level?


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
),

total_field_count as (
    select
        unique_question_spine.form_id,
        unique_question_spine.section_id,
        count(*) as num_fields
    from
        unique_question_spine
    group by unique_question_spine.form_id, unique_question_spine.section_id
),

calculations_and_join as (
    select
    {{ dbt_utils.surrogate_key(['ca_count.case_id', 'total_field_count.section_id']) }} as unique_id,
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
)

select *
from calculations_and_join
where case_id is not null
order by calculations_and_join.case_id
