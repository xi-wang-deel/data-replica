-- legalpad_product_cases.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'unique_key',
    tags = ['legalpad_product']
  )
}}

with final as (
    select *
    from {{ ref('int_legalpad_product_users_joined_to_cases') }}
    where case_id is not null
)

select *
from final
