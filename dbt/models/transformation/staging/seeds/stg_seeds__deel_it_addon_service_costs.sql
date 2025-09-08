-- stg_seeds__deel_it_addon_service_costs

{{ config(
    materialized = 'view',
    schema = 'seeds',
    tags = ['bi_daily']
) }}

with final as (

    select
        {{ dbt_utils.generate_surrogate_key(['addon_id', 'duration']) }} as unique_key,
        addon_id,
        duration,
        addon_type,
        addon_name,
        service_cost_prc_of_purchase,
        service_cost_fixed_usd
    from {{ ref('addon_service_costs') }}

)

select * from final
