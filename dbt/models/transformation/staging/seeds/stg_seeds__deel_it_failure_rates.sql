-- stg_seeds__deel_it_failure_rates

{{ config(
    materialized = 'view',
    schema = 'seeds',
    tags = ['bi_daily']
) }}

with final as (

    select
        {{ dbt_utils.generate_surrogate_key(['product_category', 'rental_length']) }} as unique_key,
        product_category,
        rental_length,
        failure_rate
    from {{ ref('failure_rates') }}

)

select * from final
