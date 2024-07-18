with incremental_metrics as (
    select
        business_unit,
        reporting_month,
        business_unit || reporting_month as unique_key,
        round(sum(revenue_usd),0) as rev_analytics
    from analytics.dbt_core.fact_organization_product_monthly
    where true
    group by all
),

source_metrics as (
    select
        business_unit,
        reporting_month,
        business_unit || reporting_month as unique_key,
        round(sum(revenue_usd),0) as rev_intermediate
    from transformation.dbt_core.int_organization_revenue_monthly
    where true
    group by all
),

final as (
    select
        coalesce(sm.business_unit, im.business_unit) as business_unit,
        coalesce(sm.reporting_month, im.reporting_month) as date,
        coalesce(sm.rev_intermediate, 0) as intermediate_revenue,
        coalesce(im.rev_analytics, 0) as analytics_revenue,
        intermediate_revenue - analytics_revenue as diff
    from
        source_metrics sm
        full outer join incremental_metrics im
            using(unique_key)
)

select *
from final
where abs(diff) > 10000
order by abs(diff) desc
