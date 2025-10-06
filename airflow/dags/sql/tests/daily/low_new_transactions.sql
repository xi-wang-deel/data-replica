/****************************************************************

Use Z-score to determine if the number of new transactions is too low.
The threshold was selected using historical values:

select
    created_at::date as date,
    count(*) as records_per_day,
    avg(records_per_day) over (order by date rows between 21 preceding and 0 following) as avg_rolling_count,
    stddev(records_per_day) over (order by date rows between 21 preceding and 0 following) as rolling_std,
    (records_per_day - avg_rolling_count) / rolling_std as z_score
from analytics.dbt_postgres_rds.fact_transactions
where date >= dateadd(y, -1, current_date)
group by date
order by z_score

****************************************************************/

with history as (
    select
        created_at::date as date,
        count(*) as cnt
    from raw.deel_public.transaction
    where created_at::date between dateadd(w, -3, current_date) and current_date
    group by created_at::date
    order by 1 desc
)

select
    (sum(iff(date = current_date, cnt, null)) - avg(cnt))
        / stddev(cnt) as z_score
from history
having z_score <= -1.5