with metrics as (
    select
        segment,
        region,
        reporting_month,
        segment || region || reporting_month as unique_key,
        round(sum(revenue_usd),0) as rev
    from analytics.dbt_core.fact_organization_product_monthly
    where
        true
        and reporting_month between (date_trunc(month, current_date) - interval '2 months')
            and (date_trunc(month, current_date) - interval '1 month')
    group by all
),

lag_metrics as (
    select
        segment,
        region,
        reporting_month as month,
        unique_key,
        coalesce(rev, 0) as rev,
        coalesce(lag(rev, 1, 0) over (partition by segment, region order by reporting_month asc), 0) as prev_rev,
        lag(month, 1) over (partition by segment, region order by reporting_month asc) as prev_month
    from metrics
),

final as (
    select
        segment,
        region,
        month,
        prev_month,
        unique_key,
        rev,
        prev_rev,
        rev - prev_rev as rev_diff,
        round((prev_rev - rev) / nullif(prev_rev, 0), 2) as pct_change
    from lag_metrics
    where true
        and abs(rev_diff) >= 20000
        and abs(pct_change) >= 0.5
)

select
    segment,
    region,
    month,
    prev_month,
    rev,
    prev_rev,
    rev_diff,
    pct_change
from final
order by 1,2
