select
    date_trunc(week, dbt_run_started_at)::date as dbt_run_week,
    model,
    lower(schema) as schema,
    lower(database) as database,
    round(avg(total_run_time_seconds_dbt) / 60, 2) as avg_run_time_mins
from analytics.dbt_admin.fact_dbt_model_executions
where
    date_trunc(week, dbt_run_started_at) = date_trunc(week, current_date) - interval ' 1 week'
    and tags::text ilike '%"hourly"%'
group by all
order by avg_run_time_mins
desc limit 10
