-- organization_monthly_growth_revenue.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    tags = ['hourly'],
    unique_key = 'organization_monthly_growth_revenue_id',
    enabled = False
) }}


with base_org_revenues as (
    select
        orm.organization_revenues_monthly_id,
        orm.month_date,
        orm.organization_id,
        coalesce(o.cs_customer_tier, 'Other') as customer_tier,
        o.first_payment_date,
        datediff('day', date_trunc(month, o.first_payment_date), orm.month_date) as possible_days,
        datediff('month', o.first_payment_date, orm.month_date) as month_tenure,
        floor(month_tenure / 12) * 12 as month_tenure_bucket,
        coalesce(o.is_churn = true, false) as has_churned,
        orm.total_revenue_in_usd,
        orm.previous_revenue_in_usd,
        orm.latest_revenue_change,
        orm.revenue_in_usd,
        orm.revenue_in_usd - orm.previous_revenue_in_usd as monthly_rev_growth
    from
        {{ ref('int_organization_revenues_monthly') }} as orm
        left join {{ ref('dim_organization') }} as o
            on orm.organization_id = o.organization_id
    where possible_days >= 365 and orm.month_date >= dateadd(year, -1, current_date())
),

final as (
    select
        month_date,
        customer_tier,
        count(organization_id) as count_orgs,
        count_if(has_churned = true) as count_churned,
        nullifzero(count_churned) / nullifzero(count_orgs) as pct_churned,
        avg(month_tenure) as avg_months_tenure_per_org,
        median(month_tenure) as median_months_tenure_per_org,
        sum(monthly_rev_growth) as total_monthly_revenue_growth,
        avg(monthly_rev_growth) as avg_monthly_revenue_growth_per_organization,
        median(monthly_rev_growth) as median_monthly_revenue_growth_per_organization,
        avg(revenue_in_usd) as avg_revenue_in_usd,
        sum(revenue_in_usd) as total_revenue_in_usd
    from base_org_revenues
    group by 1, 2
)

select
    {{ dbt_utils.generate_surrogate_key(['month_date', 'customer_tier']) }} as organization_monthly_growth_revenue_id,
    *
from final
