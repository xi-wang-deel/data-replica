select
    date_trunc(week, dbt_run_started_at)::date as dbt_run_week,
    model,
    lower(schema) as schema,
    lower(database) as database,
    avg(total_run_time_seconds_dbt) / 60 as avg_run_time_mins_dbt
from analytics.dbt_admin.fact_dbt_model_executions
where date_trunc(week, dbt_run_started_at) = date_trunc(week, current_date) - interval ' 1 week'
group by all
order by avg_run_time_mins_dbt
desc limit 10
