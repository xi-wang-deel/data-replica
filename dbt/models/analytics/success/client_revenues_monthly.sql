{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "success",
    tags = ["hourly", "success"]
) }}

-- Description: CLIENT level aggregate for revenue

with monthly_base as (
    select
        date_trunc(month, d.date) as month_date,
        fr.profile_id,
        fr.organization_id,
        round(sum(fr.revenue_in_usd), 2) as revenue_in_usd,
        round(sum(iff(rs.is_saas = true, fr.revenue_in_usd, 0)), 2) as saas_revenue_in_usd,
        round(sum(iff(rs.revenue_category = 'EOR', fr.revenue_in_usd, 0)), 2) as eor_revenue_in_usd,
        round(sum(iff(rs.revenue_category = 'Contractor fees', fr.revenue_in_usd, 0)), 2) as contractor_revenue_in_usd,
        round(sum(iff(rs.revenue_category = 'Deel shield', fr.revenue_in_usd, 0)), 2) as shield_revenue_in_usd,
        round(sum(iff(rs.revenue_category not in ('EOR', 'Contractor fees', 'Deel shield'), fr.revenue_in_usd, 0)), 2) as other_revenue_in_usd
    from {{ ref('dim_date') }} d
        left join {{ ref('fact_revenues') }} fr
            on fr.sales_revenue_date::date = d.date
        join {{ ref('dim_revenue_stream') }} rs
            on rs.revenue_stream_id = fr.revenue_stream_id
    group by 1, 2, 3
)

select
    month_date,
    profile_id,
    organization_id,
    revenue_in_usd,
    saas_revenue_in_usd,
    eor_revenue_in_usd,
    contractor_revenue_in_usd,
    shield_revenue_in_usd,
    other_revenue_in_usd,

    -- lag comparisons for monthly pct change
    lag(revenue_in_usd, 1, null) over (partition by profile_id, organization_id order by month_date) as previous_revenue_in_usd,
    lag(saas_revenue_in_usd, 1, null) over (partition by profile_id, organization_id order by month_date) as previous_saas_revenue_in_usd,
    round(coalesce(saas_revenue_in_usd - previous_saas_revenue_in_usd, 0) / nullif(previous_saas_revenue_in_usd,0),2) as latest_saas_revenue_change,
    round(coalesce(revenue_in_usd - previous_revenue_in_usd, 0) / nullif(previous_revenue_in_usd,0),2) as latest_total_revenue_change

from monthly_base