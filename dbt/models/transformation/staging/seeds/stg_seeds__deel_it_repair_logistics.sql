-- stg_seeds__deel_it_repair_logistics

{{ config(
    materialized = 'view',
    schema = 'seeds',
    tags = ['bi_daily']
) }}

with final as (

    select
        product_category,
        repair_logistics
    from {{ ref('repair_logistics') }}

)

select * from final
