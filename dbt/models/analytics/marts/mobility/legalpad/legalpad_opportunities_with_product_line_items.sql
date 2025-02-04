-- legalpad_opportunities_with_product_line_items.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'opportunity_line_item_id',
    tags = ['legalpad']
  )
}}

with final as (
    select *
    from {{ ref('int_salesforce_legalpad_opportunities_with_product_line_items') }}
)

select *
from final
