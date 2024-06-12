-- int_organization_revenue_daily

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with revenues as ( -- get all revenues records
    select *
    from {{ ref('int_contract_revenue_daily') }}
),

final as ( -- group by day and list key revenue KPIs at organization level
    select
        {{ dbt_utils.generate_surrogate_key(['date', 'organization_id', 'business_unit', 'primary_product_code']) }}
            as unique_key,
        organization_id,
        business_unit,
        primary_product_code,
        date::date as date,
        round(sum(saas_revenue_usd), 2) as saas_revenue_usd,
        round(sum(revenue_usd), 2) as revenue_usd,
        round(sum(mrr_usd), 2) as mrr_usd,
        round(sum(arr_usd), 2) as arr_usd
    from revenues
    group by all
)

select *
from final
