/****************************************************************

If past monthly cumulitive revenue decreases by 50k from previous day,
then send the alert.

****************************************************************/

with cte_prev_month as (select *
                        from transformation.dbt_internal_metrics.monthly_agg_revnue_daily
                        where rev_month < to_char(CURRENT_DATE, 'YYYY-MM') and ingestion_date > current_date -7)

select a.*,
       b.rev_month         as prev_rev_month,
       b.total_revenue_usd as prev_total_revenue_usd,
       b.ingestion_date    as prev_ingestion_date
from cte_prev_month a
         join cte_prev_month b on a.rev_month = b.rev_month
    and a.revenue_stream_id = b.revenue_stream_id
    and (a.total_revenue_usd + 50000) <= b.total_revenue_usd
order by a.rev_month desc;