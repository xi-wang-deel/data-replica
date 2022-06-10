{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revenue_driver_tree",
    tags = ["hourly", "revenue"],
) }}

with saas_revenue_input as (
    select
           fr.contract_id,
           date_trunc('month', fr.revenue_date) as analysed_mth,
           round(sum(fr.revenue_in_usd)) as revenue_in_usd
    from {{ ref('fact_revenues') }} fr
    where
        fr.revenue_stream_id in (28)
        and fr.contract_id is not null
    group by 1,2
),

previous_and_next_revenue as (
    select
        contract_id,
        analysed_mth,
        case
           when lag(analysed_mth) over(partition by contract_id order by analysed_mth) = analysed_mth - interval '1 month'
               then lag(revenue_in_usd) over(partition by contract_id order by analysed_mth)
        end as previous_revenue,
        revenue_in_usd,
        case
           when lead(analysed_mth) over(partition by contract_id order by analysed_mth) = analysed_mth + interval '1 month'
               then lead(revenue_in_usd) over(partition by contract_id order by analysed_mth)
        end as next_revenue
    from saas_revenue_input
    order by 2
),

final_q as (
    select
        contract_id,
        analysed_mth,
        previous_revenue,
        revenue_in_usd,
        next_revenue
    from previous_and_next_revenue

    union

    select
        contract_id,
        analysed_mth + interval '1 month' as analysed_mth,
        revenue_in_usd as previous_revenue,
        next_revenue as revenue_in_usd,
        -1 as next_revenue
    from previous_and_next_revenue
    where next_revenue is null
    order by 1,2
)

select
    analysed_mth,
    case
        when revenue_in_usd is null and previous_revenue is not null then '1) Negative'
        when revenue_in_usd < previous_revenue then '1) Negative'
        when revenue_in_usd is not null and previous_revenue is null then '2) Positive'
        when revenue_in_usd > previous_revenue then '2) Positive'
        when revenue_in_usd = previous_revenue then '3) The same'
    end as level_1,
    case
        when revenue_in_usd is null and previous_revenue is not null then '1.1) Churn'
        when revenue_in_usd < previous_revenue then '1.2) Downsell'
        when revenue_in_usd is not null and previous_revenue is null then '2.1) New contracts'
        when revenue_in_usd > previous_revenue then '2.2) Upsell'
        when revenue_in_usd = previous_revenue then '3) The same'
    end as level_2,
    count(*) as count_number_of_contracts,
    count(*) / sum(count(*)) over(partition by analysed_mth) as pct_of_contracts,
    avg(coalesce(previous_revenue,0)) as avg_previous_revenue,
    avg(coalesce(revenue_in_usd,0)) as avg_revenue,
    round((avg_revenue - avg_previous_revenue) * count_number_of_contracts) as net_change,
    sum(net_change) over(partition by analysed_mth, level_1) as total_net_change_l1,
    sum(net_change) over(partition by analysed_mth) as total_net_change
from final_q
group by 1,2,3
order by 1,2,3