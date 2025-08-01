-- stg_seeds__deel_it_end_of_contract_purchase_costs_as_pct_of_rrp

{{ config(
    materialized = 'view',
    schema = 'seeds',
    tags = ['bi_daily']
) }}

with final as (

    select
        {{ dbt_utils.generate_surrogate_key(['product_brand', 'used_months', 'purchase_cost_as_pct_of_rrp']) }} as unique_key,
        product_brand,
        used_months,
        purchase_cost_as_pct_of_rrp
    from {{ ref('end_of_contract_purchase_costs_as_pct_of_rrp') }}

)

select *
from final
