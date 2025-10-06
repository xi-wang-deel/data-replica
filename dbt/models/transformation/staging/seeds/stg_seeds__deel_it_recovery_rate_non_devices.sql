-- stg_seeds__deel_it_recovery_rate_non_devices

{{ config(
    materialized = 'view',
    schema = 'seeds',
    tags = ['bi_daily']
) }}

with final as (

    select
        {{ dbt_utils.generate_surrogate_key(['product_category','recovery_rate']) }} as unique_key,
        product_category,
        recovery_rate
    from {{ ref('recovery_rate_non_devices') }}

)

select * from final
