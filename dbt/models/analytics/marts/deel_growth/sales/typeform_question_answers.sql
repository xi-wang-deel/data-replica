-- typeform_question_answers.sql
{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sales',
    tags = ['daily']
) }}

with final as (
    select * from {{ ref('int_typeform_question_answers') }}
)

select * from final
