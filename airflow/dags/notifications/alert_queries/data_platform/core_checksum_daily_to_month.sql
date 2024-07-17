with unioned_sums as (
    select
        'daily' as model,
        sum(contracts_new)::int as contracts_new,
        sum(contracts_ended)::int as contracts_ended,
        sum(saas_revenue_usd)::int as saas_revenue_usd,
    from analytics.dbt_core.fact_region_segment_product_monthly
    where reporting_month < date_trunc(month, current_date)
    group by 1

    union all

    select
        'monthly' as model,
        sum(contracts_new)::int as contracts_new,
        sum(contracts_ended)::int as contracts_ended,
        sum(saas_revenue_usd)::int as saas_revenue_usd
    from analytics.dbt_core.fact_organization_monthly
    where reporting_month < date_trunc(month, current_date)
    group by 1
),

unpivot as (
    select
    *
    from
        unioned_sums
    unpivot (
        value for field in (

            contracts_new,
            contracts_ended,
            saas_revenue_usd
      )
    ) as unpvt
),

pivoted as (
    select
        field,
        "'daily'" as daily,
        "'monthly'" as monthly
    from unpivot
    pivot(sum(value)
      for model in (
        'daily',
        'monthly')
      )
    order by field
)

select
    field,
    daily,
    monthly,
    coalesce(daily,0) - coalesce(monthly,0) as diff
from pivoted
where abs(diff) > 0
