-- fintech_dbt_worst_performers

select
    schema,
    name as model_name,
    round(total_node_runtime/60,2) as total_runtime_minutes,
    query_completed_at::date as model_run_completed_at
from raw.dbt_artifacts.model_executions
where schema in ('finance', 'payments', 'treasury', 'fintech')
and query_completed_at >= dateadd(day, -7, current_date)
qualify row_number() over (partition by name order by run_started_at desc) = 1
order by total_node_runtime desc
limit 5
