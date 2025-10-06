-- legalpad_product_questionnaire_comments.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'comment_id',
    tags = ['legalpad_product']
  )
}}

with final as (
    select *
    from {{ ref('int_legalpad_product_questionnaire_comments') }}
    where comment_id is not null
)

select *
from final
