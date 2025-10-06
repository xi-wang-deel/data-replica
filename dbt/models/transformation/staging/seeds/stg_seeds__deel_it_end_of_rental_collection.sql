-- stg_seeds__deel_it_end_of_rental_collection

{{ config(
    materialized = 'view',
    schema = 'seeds',
    tags = ['bi_daily']
) }}

with final as (

    select
        {{ dbt_utils.generate_surrogate_key(['product_category','collection_cost_usd']) }} as unique_key,
        product_category,
        collection_cost_usd
    from {{ ref('end_of_rental_collection') }}

)

select * from final
