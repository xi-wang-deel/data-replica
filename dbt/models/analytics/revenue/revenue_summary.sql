{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revenue",
    tags = ["fact_revenues", "revenue"]
) }}

with rev_development as (
    select rs.revenue_stream,
        sum(case when date_part('day', revenue_date) <= date_part('day', CURRENT_TIMESTAMP)-1 then revenue_in_usd else 0 end) revenue_mtd_last_3_months,
        sum(revenue_in_usd) revenue_total_last_3_months
    from {{ref('fact_revenues')}} fr
    join {{ref('dim_revenue_stream')}} rs on rs.revenue_stream_id = fr.revenue_stream_id
    where to_char(revenue_date, 'YYYY-MM') in (to_char(CURRENT_TIMESTAMP - interval '1 month', 'YYYY-MM'), to_char(CURRENT_TIMESTAMP - interval '2 month', 'YYYY-MM'), to_char(CURRENT_TIMESTAMP - interval '3 month', 'YYYY-MM'))
    group by 1
    order by 1
), rev_stats as (
    select to_char(revenue_date, 'YYYY-MM') mth, rs.revenue_stream, round(sum(revenue_in_usd)) actual_revenue,
      round(sum(case when date_part('day', revenue_date) <= date_part('day', CURRENT_TIMESTAMP)-1 then revenue_in_usd else 0 end)) actual_revenue_mtd
    from {{ref('fact_revenues')}} fr
    join {{ref('dim_revenue_stream')}} rs on rs.revenue_stream_id = fr.revenue_stream_id
    where to_char(revenue_date, 'YYYY-MM') >= '2021-08'
    group by 1,2
    order by 1
)

select rf.revenue_stream, rf.month,
    case when rf.month = (to_char(CURRENT_TIMESTAMP, 'YYYY-MM')) then 1 else 0 end is_current_month,
    rf.target as target_revenue, actual_revenue,
    case when rf.month = (to_char(CURRENT_TIMESTAMP, 'YYYY-MM')) then round(rs.actual_revenue_mtd / ( revenue_mtd_last_3_months / revenue_total_last_3_months)) else null end eom_projected_revenue
from {{ref('revenue_forecasts')}} rf
left join rev_stats rs on rs.revenue_stream = rf.revenue_stream and rs.mth = rf.month
left join rev_development rh on rh.revenue_stream = rf.revenue_stream
