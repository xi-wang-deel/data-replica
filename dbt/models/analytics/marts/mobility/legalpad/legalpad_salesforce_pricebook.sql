-- legalpad_salesforce_pricebook.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'product_id',
    tags = ['legalpad']
  )
}}

with final as (
    select *
    from {{ ref('int_salesforce_legalpad_products_pricebook') }}
)

select *
from final
