-- stg_seeds__deel_it_transfer_costs

{{ config(
    materialized = 'view',
    schema = 'seeds',
    tags = ['bi_daily']
) }}

with final as (

    select
        {{ dbt_utils.generate_surrogate_key(['country_code','transfer_cost_usd']) }} as unique_key,
        country_code,
        transfer_cost_usd
    from {{ ref('transfer_costs') }}

)

select * from final
