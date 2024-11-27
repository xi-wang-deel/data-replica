with incremental_metrics as (
    select
        business_unit,
        reporting_month,
        business_unit || reporting_month as unique_key,
        round(sum(revenue_usd),0) as rev_analytics,
        round(sum(existing_business_revenue_usd),0) as existing_business_rev_analytics
    from analytics.core.fact_organization_product_monthly
    where true
    group by all
),

source_metrics as (
    select
        orm.business_unit,
        orm.reporting_month,
        orm.business_unit || orm.reporting_month as unique_key,
        round(sum(orm.revenue_usd),0) as rev_intermediate,
        round(sum(existing_business_revenue_usd),0) as existing_business_rev_intermediate
    from
        transformation.core.int_organization_revenue_monthly as orm
        /* filter out deleted organizations (known difference due to organization join in spine) */
        left join raw.deel_public.organizations as o
            on o.id::text = orm.organization_id
    where
        true
        and o.deletedat is null
    group by all
),

final as (
    select
        coalesce(sm.business_unit, im.business_unit) as business_unit,
        coalesce(sm.reporting_month, im.reporting_month) as date,
        coalesce(sm.rev_intermediate, 0) as intermediate_revenue,
        coalesce(im.rev_analytics, 0) as analytics_revenue,
        intermediate_revenue - analytics_revenue as diff_rev,
        coalesce(sm.existing_business_rev_intermediate, 0) as existing_business_rev_intermediate,
        coalesce(im.existing_business_rev_analytics, 0) as existing_business_rev_analytics,
        existing_business_rev_intermediate - existing_business_rev_analytics as diff_existent_business,

    from
        source_metrics sm
        full outer join incremental_metrics im
            using(unique_key)
)

select *
from final
where abs(diff_rev) > 10000 or abs(diff_existent_business) > 10000
order by abs(diff_rev) desc, abs(diff_existent_business) desc
