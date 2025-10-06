-- fact_product_recommendations_adoption.sql
{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    tags = ['core', 'product_data_hub']
  )
}}

-- WIP: This model is still being tested

with final as (
    select * from {{ ref('int_product_recommendations_adoption') }}
)

select *
from final
