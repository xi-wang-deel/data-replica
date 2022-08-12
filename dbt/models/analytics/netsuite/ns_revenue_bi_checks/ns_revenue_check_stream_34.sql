{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "netsuite",
    tags = ["netsuite", "hourly"]
) }}

-- test to compare NS Revenue with Data Team Revenue Calculation
with parent_invoice_rollup as (
    select
        revenue_stream_id,
        parent_invoice_id,
        date_trunc('month',to_date(revenue_date)) as revenue_month,
        sum(revenue_local_currency) as revenue_local_currency,
        sum(revenue_usd) as revenue_usd
    from analytics.dbt_revenue.transactional_revenue
    where parent_invoice_id is not null
    group by 1, 2,3
),

parent_invoice as (
    select
        p.revenue_stream_id,
        p.parent_invoice_id,
        i.paid_at::date as revenue_date,
        i.currency,
        i.fx_rate,
        i.client_profile_id as profile_id,
        p.revenue_month,
        p.revenue_local_currency,
        p.revenue_usd
    from
        parent_invoice_rollup as p
        join analytics.dbt_postgres_rds.fact_invoices as i
            on p.parent_invoice_id = i.invoice_id
),


ns_revenues as (
    select
        revenue_stream_id,
        entity_name,
        entity_id,
        journal_entry_id,
        date_trunc('month',to_date(transaction_date)) as revenue_month,
        sum(transaction_amount) as transaction_amount
    from transformation.dbt_netsuite.ns_transactions
    where account_type_name = 'Income'
        and revenue_stream_id is not null
        and deleted_at is null
        and revenue_stream_id = 34
        and transaction_date >= '2021-01-01'
        and transaction_date < '2022-05-01'
    group by 1,2,3,4,5
),

looker_revenues as (
    select
        revenue_stream_id,
        revenue_month,
        parent_invoice_id,
        sum(revenue_usd) as revenue_usd
    from
        parent_invoice
    where
        revenue_stream_id = 34
        and revenue_date >= '2021-01-01'
        and revenue_date < '2022-05-01'
        and revenue_usd != 0
    group by 1,2,3
),

final_query as (
    select
        coalesce(ci.revenue_stream_id, ta.revenue_stream_id) as revenue_stream_id,
        ta.parent_invoice_id,
        ci.entity_id,
        ci.journal_entry_id,
        round(ta.revenue_usd,2) as looker_revenue,
        coalesce(ci.revenue_month,ta.revenue_month) as revenue_month,
        round(ci.transaction_amount,2) as ns_revenue
    from ns_revenues ci
    full outer join looker_revenues as ta
        on ta.revenue_stream_id = ci.revenue_stream_id
        and ta.parent_invoice_id = ci.entity_id
        and ta.revenue_month = ci.revenue_month
        and ta.revenue_stream_id = 34
),

test as (
select
    revenue_stream_id,
    parent_invoice_id,
    revenue_month,
    entity_id,
    journal_entry_id,
    case
        when round(looker_revenue,2) = round(ns_revenue,2) then '1) Match'
        when round(looker_revenue,2) > round(ns_revenue,2) then '2) Looker revenue > NS revenue'
        when round(looker_revenue,2) < round(ns_revenue,2) then '3) Looker revenue < NS revenue'
        when round(looker_revenue,2) is null and round(ns_revenue,2) is not null then '4) Nothing in Looker, exists in Netsuite'
        when round(looker_revenue,2) is not null and round(ns_revenue,2) is null then '5) Nothing in NS, exists in Looker'
    end as comparison_outcome,
    round(sum(looker_revenue),2) as looker_revenue,
    round(sum(ns_revenue),2) as ns_revenue
from final_query
--where comparison_outcome = '1) Match'
group by 1,2,3,4,5,6
order by 1,2
)

select
    revenue_stream_id,
    parent_invoice_id,
    entity_id,
    journal_entry_id,
    revenue_month,
    comparison_outcome,
    round(sum(looker_revenue),2) as looker_revenue,
    round(sum(ns_revenue),2) as ns_revenue
from test
--where comparison_outcome = '1) Match'
--where comparison_outcome = '2) Looker revenue > NS revenue'
--where comparison_outcome = '3) Looker revenue < NS revenue'
--where comparison_outcome = '4) Nothing in Looker, exists in Netsuite'
--where comparison_outcome = '5) Nothing in NS, exists in Looker'
group by 1,2,3,4,5,6
order by 2

