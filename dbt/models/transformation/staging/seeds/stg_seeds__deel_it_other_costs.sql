-- stg_seeds__deel_it_other_costs

{{ config(
    materialized = 'view',
    schema = 'seeds',
    tags = ['bi_daily']
) }}

with final as (

    select
        product_category,
        avg_other_cost_usd
    from {{ ref('other_costs') }}

)

select * from final
