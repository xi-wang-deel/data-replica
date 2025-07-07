-- stg_google_sheets_deel__map_sales_product_code_primary_product.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['salesforce'],
    enabled = False
  )
}}

with final as (
    select
        domain_product_name,
        lower(primary_product_code) as primary_product_code,
        business_unit
    from {{ source('google_sheets_inhouse_ingestion', 'map_sales_product_code_primary_product') }}
)

select * from final
