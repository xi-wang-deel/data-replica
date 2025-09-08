-- stg_seeds__deel_it_residual_values

{{ config(
    materialized = 'view',
    schema = 'seeds',
    tags = ['bi_daily']
) }}

with final as (

    select
        {{ dbt_utils.generate_surrogate_key(['products__brand', 'subscription_length']) }} as unique_key,
        products__brand as product_brand,
        subscription_length,
        residual_value_pct
    from {{ ref('residual_values') }}

)

select * from final
