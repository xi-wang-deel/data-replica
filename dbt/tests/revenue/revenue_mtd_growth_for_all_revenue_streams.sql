{{config(
    tags = ["revenue"]
)}}
select 1
where 1=0
/*
TODO to be redefined as warning or rather a chart in Looker
with main_data as (
  select
    to_char(revenue_date, 'YYYY-MM') mth,
    dr.revenue_stream,
    case when to_char(revenue_date, 'YYYY-MM') = (to_char(CURRENT_TIMESTAMP, 'YYYY-MM')) then 1 else 0 end is_current_month,
    round(sum(case when date_part('day', CURRENT_TIMESTAMP)-1 >= date_part('day', revenue_date) then revenue_in_usd else 0 end)) rev_mtd_this_month
  from
    {{ref('fact_revenues')}} fr
    join {{ref('dim_revenue_stream')}} dr on dr.revenue_stream_id = fr.revenue_stream_id
  where
    revenue_date >= to_char(CURRENT_TIMESTAMP-interval '2 months', 'YYYY-MM-01')
    and revenue_date <= CURRENT_TIMESTAMP
    and date_part('day', revenue_date) >= 7
  group by 1,2
  having rev_mtd_this_month > 5000
  order by 1 desc
),
prev_month as (
  select *,
    nullif(lag(rev_mtd_this_month) over (partition by revenue_stream order by mth),0) rev_mtd_prev_month
  from main_data
  order by 2 asc, 1 desc
),
mom_diffs as (
  select *, round((rev_mtd_this_month - rev_mtd_prev_month) / rev_mtd_prev_month,3) actual_diff
  from prev_month
),
with_prev_month as (
  select mth, is_current_month, revenue_stream, rev_mtd_this_month, rev_mtd_prev_month, actual_diff, lag(actual_diff) over(partition by revenue_stream order by mth) previous_diff
  from mom_diffs
  order by 2 asc, 1 desc
)
select *,
    case
        when abs(actual_diff) > abs(previous_diff) * 1.5 then 1
        when abs(actual_diff) < abs(previous_diff) / 1.5 then 2
    end alert_on,
    case
        when abs(actual_diff) > abs(previous_diff) * 1.5 then 'too high growth'
        when abs(actual_diff) < abs(previous_diff) / 1.5 then 'too slow growth'
    end alert_on_desc
from with_prev_month
where is_current_month = 1
order by alert_on, rev_mtd_this_month desc

 */