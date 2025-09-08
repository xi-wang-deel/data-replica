-- stg_seeds__deel_it_warranty_periods

{{ config(
    materialized = 'view',
    schema = 'seeds',
    tags = ['bi_daily']
) }}

with final as (

    select
        product_category,
        warranty_months
    from {{ ref('warranty_periods') }}

)

select * from final
