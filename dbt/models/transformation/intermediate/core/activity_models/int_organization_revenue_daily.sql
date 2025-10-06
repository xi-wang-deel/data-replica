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

aggregation_daily as ( -- group by day and list key revenue KPIs at organization level
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'organization_id', 'business_unit', 'primary_product_code']) }}
            as unique_key,
        organization_id,
        business_unit,
        primary_product_code,
        reporting_date,
        round(sum(new_logo_revenue_usd), 2) as new_logo_revenue_usd,
        round(sum(cross_sell_revenue_usd), 2) as cross_sell_revenue_usd,
        round(sum(existing_business_revenue_usd), 2) as existing_business_revenue_usd,
        round(sum(new_logo_saas_revenue_usd), 2) as new_logo_saas_revenue_usd,
        round(sum(cross_sell_saas_revenue_usd), 2) as cross_sell_saas_revenue_usd,
        round(sum(existing_business_saas_revenue_usd), 2) as existing_business_saas_revenue_usd,
        round(sum(saas_revenue_usd), 2) as saas_revenue_usd,
        round(sum(saas_revenue_deel_governed_usd), 2) as saas_revenue_deel_governed_usd,
        round(sum(service_revenue_usd), 2) as service_revenue_usd,
        round(sum(recurring_revenue_usd), 2) as recurring_revenue_usd,
        round(sum(unrealized_commitment_revenue_usd), 2) as unrealized_commitment_revenue_usd,
        round(sum(revenue_usd), 2) as revenue_usd,
        round(sum(arr_usd), 2) as arr_usd
    from revenues
    group by all
),

final as (
    select
        *,
        saas_revenue_usd > 0 or service_revenue_usd > 0 as is_organization_generating_saas_service_revenue_daily
    from aggregation_daily
)

select *
from final
