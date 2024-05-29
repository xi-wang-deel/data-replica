-- stg_google_sheets_deel__map_marketing_campaign_category_primary_product.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        domain_product_name,
        primary_product_code,
        business_unit
    from {{ source('google_sheets', 'map_marketing_campaign_category_primary_product') }}
)

select * from final
