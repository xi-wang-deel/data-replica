{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revenue",
    tags = ["fact_revenues", "revenue"]
) }}

with rev_development as (
    select
        rs.revenue_stream,
        sum(case when date_part('day', revenue_date) <= date_part('day', CURRENT_TIMESTAMP)-1 then revenue_in_usd else 0 end) revenue_mtd_last_3_months,
        sum(revenue_in_usd) revenue_total_last_3_months
    from
        {{ref('fact_revenues')}} fr
        join {{ref('dim_revenue_stream')}} rs
            on rs.revenue_stream_id = fr.revenue_stream_id
    where
        to_char(revenue_date, 'YYYY-MM') in (to_char(CURRENT_TIMESTAMP - interval '1 month', 'YYYY-MM'), to_char(CURRENT_TIMESTAMP - interval '2 month', 'YYYY-MM'), to_char(CURRENT_TIMESTAMP - interval '3 month', 'YYYY-MM'))
    group by 1
    order by 1
), rev_stats as (
    select
        to_char(revenue_date, 'YYYY-MM') mth,
        rs.revenue_stream,
        rs.revenue_category,
        round(sum(revenue_in_usd)) actual_revenue,
        round(sum(case when date_part('day', revenue_date) <= date_part('day', CURRENT_TIMESTAMP)-1 then revenue_in_usd else 0 end)) actual_revenue_mtd
    from
        {{ref('fact_revenues')}} fr
        join {{ref('dim_revenue_stream')}} rs
            on rs.revenue_stream_id = fr.revenue_stream_id
    where
        to_char(revenue_date, 'YYYY-MM') >= '2021-08'
    group by 1,2,3
    order by 1
), eor_contracts_input as (
    select
        sum(case when day < date_trunc('month', CURRENT_TIMESTAMP) then count_eor_contracts_active else 0 end) count_eor_contracts_active_in_last_3_mths,
        sum(case when day > date_trunc('month', CURRENT_TIMESTAMP) then count_eor_contracts_active else 0 end) count_eor_contracts_active_this_month
    from
        {{ref('client_activity')}} ca
    where
        ca.IS_MONTH_LAST_DAY_OR_NOW = 1
        and COUNT_EOR_CONTRACTS_ACTIVE > 0
        and day >= date_trunc('month', CURRENT_TIMESTAMP - interval '3 months')
), eor_revenue_input as (
    select
        sum(revenue_in_usd) as eor_revenue_in_usd_last_3_months
    from
        {{ref('fact_revenues')}} fr
        join {{ref('dim_revenue_stream')}} dr
            on dr.revenue_stream_id = fr.revenue_stream_id
    where
        dr.revenue_stream = 'eorRevenues'
        and fr.revenue_date >= date_trunc('month', CURRENT_TIMESTAMP - interval '3 months')
        and fr.revenue_date < date_trunc('month', CURRENT_TIMESTAMP)
)

select
    rf.revenue_stream,
    rf.month,
    case when rf.month = (to_char(CURRENT_TIMESTAMP, 'YYYY-MM')) then 1 else 0 end is_current_month,
    rf.target as target_revenue,
    rs.actual_revenue,
    case
        when rf.month = (to_char(CURRENT_TIMESTAMP, 'YYYY-MM')) and rf.revenue_stream in ('eorRevenues') then
            greatest(round(eci.count_eor_contracts_active_this_month * (eri.eor_revenue_in_usd_last_3_months / nullif(eci.count_eor_contracts_active_in_last_3_mths,0))),
                           rs.actual_revenue)
        when rf.month = (to_char(CURRENT_TIMESTAMP, 'YYYY-MM'))
            then round(rs.actual_revenue_mtd / nullif((revenue_mtd_last_3_months / nullif(revenue_total_last_3_months,0)),0))
        else null
    end as eom_projected_revenue
from
    {{ref('revenue_forecasts')}} rf
    left join rev_stats rs
        on rs.revenue_stream = rf.revenue_stream and rs.mth = rf.month
    left join rev_development rh
        on rh.revenue_stream = rf.revenue_stream
    left join eor_contracts_input eci
        on 1=1
    left join eor_revenue_input eri
        on 1=1
order by rf.revenue_stream asc, rf.month asc