-- legalpad_opportunities_with_product_line_items.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sales_legalpad',
    unique_key = 'opportunity_line_item_id',
    tags = ['legalpad']
  )
}}

with opportunities_products as (
    select
        opportunity_line_item_id,
        opportunity_id,
        opportunity_name,
        line_item_name,
        product_name,
        product_type,
        quantity,
        unit_price,
        list_price,
        total_price,
        probability,
        close_date,
        stage,
        owner_name,
        product_2_id,
        pricebook_product_id,
        opplineitem_created_date
    from
        {{ ref("int_salesforce_legalpad_opportunities_with_product_line_items") }}
)

select *
from opportunities_products
