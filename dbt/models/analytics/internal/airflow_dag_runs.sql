{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'internal_metrics',
    tags = ['airflow']
) }}

select
    dag_id,
    execution_date,
    count(*) as task_count,
    count_if(state = 'failed') = 0 as is_successful_dag
from {{ ref('airflow_logs') }}
group by
    1, 2