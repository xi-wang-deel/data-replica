-- fintech_dbt_invoice_models_monitoring

select
    name as model_name,
    date_trunc('week', query_completed_at) as week,
    avg(round(total_node_runtime/60,2)) as total_runtime_minutes,
    lag(total_runtime_minutes, 1) over(partition by model_name order by week asc) as previous_week_result,
    round((total_runtime_minutes - previous_week_result)*100 / previous_week_result, 2) as wow_change,
    lag(total_runtime_minutes, 2) over(partition by model_name order by week asc) as previous_2_week_result,
    round((total_runtime_minutes - previous_2_week_result)*100 / previous_2_week_result, 2) as wo2w_change,
from raw.dbt_artifacts.model_executions
where name in (
    'int_child_invoices',
    'int_payment_statements',
    'int_credit_notes',
    'int_refund_statements'
)
group by 1, 2
order by 2 desc
limit 4
