-- legalpad_salesforce_pricebook.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sales_legalpad',
    unique_key = 'product_id',
    enabled = false,
    tags = ['legalpad']
  )
}}

with pricebook as (
    select
        -- ids
        pricebook.product_id,
        pricebook.pricebook_entry_id,
        pricebook.product_2_id,
        pricebook.pricebook_2_id,
        pricebook.pricebook_id,

        -- strings
        pricebook.name,
        pricebook.product_name,
        pricebook.product_type,
        pricebook.pricebook_2_name,

        -- booleans
        pricebook.is_active,
        pricebook.pricebook_is_active,

        -- numerics
        pricebook.unit_price,

        -- dates
        pricebook.last_modified_date
    from
        {{ ref('int_salesforce_legalpad_products_pricebook') }} as pricebook
)

select *
from pricebook
