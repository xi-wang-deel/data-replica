-- stg_google_sheets_deel__search_keywords_product_code_mapping

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['bi_daily']
) }}

with mapping as (
    select
        keyword as keyword,
        primary_product_code,
        business_unit
    from {{ source('google_sheets_inhouse_ingestion', 'search_keywords_product_code_mapping') }}
)

select * from mapping
