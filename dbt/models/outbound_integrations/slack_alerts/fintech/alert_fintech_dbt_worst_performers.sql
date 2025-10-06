-- alert_fintech_dbt_worst_performers

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

select
    schema,
    model as model_name,
    round(total_run_time_seconds_dbt / 60, 2) as total_runtime_minutes,
    dbt_run_completed_at::date as model_run_completed_at
from {{ ref('stg_dbt_artifacts__model_executions') }}
where
    schema in ('finance', 'payments', 'treasury', 'fintech')
    and dbt_run_completed_at >= dateadd(day, -7, current_date)
qualify row_number() over (partition by model order by dbt_run_started_at desc) = 1
order by total_run_time_seconds_dbt desc
limit 5
