{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "netsuite",
    tags = ["netsuite", "hourly"]
) }}

with
ns_revenues as (
    select
        ci.revenue_stream_id,
        ci.entity_name,
        ci.entity_id,
        coalesce(ft.card_transaction_id, fts.card_transaction_id) as card_transaction_id,
        date_trunc('month',to_date(ci.transaction_date)) as revenue_month,
        ci.journal_entry_id,
        sum(ci.transaction_amount) as transaction_amount
    from transformation.dbt_netsuite.ns_transactions as ci
     left join analytics.dbt_postgres_rds.fact_withdrawal as fw
        on fw.withdrawal_id = ci.entity_id
        and ci.entity_name = 'withdrawal'
     left join analytics.dbt_postgres_rds.fact_transactions as ft
        on fw.transaction_id = ft.transaction_id
    left join analytics.dbt_postgres_rds.fact_transactions as fts
        on fts.transaction_id = ci.entity_id
        and ci.entity_name = 'transaction'
    where ci.account_type_name = 'Income'
        and ci.revenue_stream_id is not null
        and ci.deleted_at is null
        and ci.revenue_stream_id = 13
        and ci.transaction_date < '2022-05-01'
        and ci.transaction_date >= '2021-01-01'
    group by 1,2,3,4,5,6
),

looker_revenues as (
    select
        ft.revenue_stream_id,
        ft.card_transaction_id,
        date_trunc('month',revenue_date) as revenue_month,
        sum(ft.revenue_usd) as revenue_usd
    from
        analytics.dbt_revenue.transactional_revenue as ft
    where
        ft.revenue_stream_id = 13
        and ft.revenue_date >= '2021-01-01'
        and ft.revenue_date < '2022-05-01'
        and revenue_usd != 0
    group by 1,2,3
),

final_query as (
    select
        coalesce(ci.revenue_stream_id, ta.revenue_stream_id) as revenue_stream_id,
        ta.card_transaction_id,
        ci.entity_id,
        ci.entity_name,
        ci.journal_entry_id,
        round(ta.revenue_usd,2) as looker_revenue,
        coalesce(ci.revenue_month,ta.revenue_month) as revenue_month,
        round(ci.transaction_amount,2) as ns_revenue
    from ns_revenues ci
    full outer join looker_revenues as ta
        on ta.revenue_stream_id = ci.revenue_stream_id
        and ta.card_transaction_id = ci.card_transaction_id
        and ta.revenue_month = ci.revenue_month
        and ta.revenue_stream_id = 13
),

test as (
select
    revenue_stream_id,
    card_transaction_id,
    entity_id,
    entity_name,
    revenue_month,
    journal_entry_id,
    case
        when looker_revenue = ns_revenue then '1) Match'
        when looker_revenue > ns_revenue then '2) Looker revenue > NS revenue'
        when looker_revenue < ns_revenue then '3) Looker revenue < NS revenue'
        when looker_revenue is null and ns_revenue is not null then '4) Nothing in Looker, exists in Netsuite'
        when looker_revenue is not null and ns_revenue is null then '5) Nothing in NS, exists in Looker'
    end as comparison_outcome,
    round(sum(looker_revenue),2) as looker_revenue,
    round(sum(ns_revenue),2) as ns_revenue
from final_query
group by 1,2,3,4,5,6,7
order by 1,2
)

select
    revenue_stream_id,
    card_transaction_id,
    entity_id,
    entity_name,
    revenue_month,
    journal_entry_id,
    comparison_outcome,
    round(sum(looker_revenue),2) as looker_revenue,
    round(sum(ns_revenue),2) as ns_revenue
from test
--where comparison_outcome = '1) Match'
--where comparison_outcome = '2) Looker revenue > NS revenue'
--where comparison_outcome = '3) Looker revenue < NS revenue'
--where comparison_outcome = '4) Nothing in Looker, exists in Netsuite'
--where comparison_outcome = '5) Nothing in NS, exists in Looker'
group by 1,2,3,4,5,6,7
order by 2