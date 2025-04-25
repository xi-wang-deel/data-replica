-- int_eor_equity_service_eligible_countries.sql
{{
  config(
    materialized = 'view',
    schema = 'core',
    tags = ['core', 'product_data_hub']
  )
}}

with final as (
    select
        region as region,
        country as country_full_name,
        {{ get_country_code('country') }} as country_code,
        extracted_at
    from {{ ref('stg_deel_wiki__eor_equity_service_eligible_countries') }}
)

select * from final
