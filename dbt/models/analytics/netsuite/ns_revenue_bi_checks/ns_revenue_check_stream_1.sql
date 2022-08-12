{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "netsuite",
    tags = ["netsuite", "hourly"]
) }}

-- test to compare NS Revenue with Data Team Revenue Calculation
with ns_revenues as (
    select
        revenue_stream_id,
        repayment_advance_id,
        date_trunc('month',to_date(transaction_date)) as revenue_month,
        sum(transaction_amount) as transaction_amount
    from transformation.dbt_netsuite.ns_transactions
    where account_type_name = 'Income'
        and revenue_stream_id is not null
        and deleted_at is null
        and revenue_stream_id = 1
        and transaction_date < '2022-05-01'
        and transaction_date >= '2021-01-01'
    group by 1,2,3
),

looker_revenues as (
    select
        revenue_stream_id,
        advance_id,
        date_trunc('month',revenue_date) as revenue_month,
        sum(revenue_usd) as revenue_usd
    from
        analytics.dbt_revenue.transactional_revenue
    where
        revenue_stream_id = 1
        and revenue_date >= '2021-01-01'
        and revenue_date < '2022-05-01'
        and revenue_usd != 0
    group by 1,2,3
),

final_query as (
    select
        coalesce(ci.revenue_stream_id, ta.revenue_stream_id) as revenue_stream_id,
        ta.advance_id,
        round(ta.revenue_usd,2) as looker_revenue,
        round(ci.transaction_amount,2) as ns_revenue,
        coalesce(ci.revenue_month,ta.revenue_month) as revenue_month
    from ns_revenues ci
    full outer join looker_revenues as ta
        on ta.revenue_stream_id = ci.revenue_stream_id
        and ta.advance_id = ci.repayment_advance_id
        and ta.revenue_stream_id = 1
        and ta.revenue_month = ci.revenue_month
),

test as (
select
    revenue_stream_id,
    advance_id,
    case
        when looker_revenue = ns_revenue then '1) Match'
        when looker_revenue > ns_revenue then '2) Looker revenue > NS revenue'
        when looker_revenue < ns_revenue then '3) Looker revenue < NS revenue'
        when looker_revenue is null and ns_revenue is not null then '4) Nothing in Looker, exists in Netsuite'
        when looker_revenue is not null and ns_revenue is null then '5) Nothing in NS, exists in Looker'
    end as comparison_outcome,
    revenue_month,
    round(sum(looker_revenue),2) as looker_revenue,
    round(sum(ns_revenue),2) as ns_revenue
from final_query
--where comparison_outcome = '1) Match'
group by 1,2,3,4
order by 1,2
)

select
    revenue_stream_id,
    advance_id,
    comparison_outcome,
    revenue_month,
    round(sum(looker_revenue),2) as looker_revenue,
    round(sum(ns_revenue),2) as ns_revenue
from test
--where comparison_outcome = '5) Nothing in NS, exists in Looker'
group by 1,2,3,4
order by 2,3


