-- stg_seeds__deel_it_financing_cost_uplifts

{{ config(
    materialized = 'view',
    schema = 'seeds',
    tags = ['bi_daily']
) }}

with final as (

    select
        {{ dbt_utils.generate_surrogate_key(['payment_type', 'rental_length']) }} as unique_key,
        lower(payment_type) as payment_type,
        rental_length,
        financing_cost_uplift
    from {{ ref('financing_cost_uplifts') }}

)

select * from final
