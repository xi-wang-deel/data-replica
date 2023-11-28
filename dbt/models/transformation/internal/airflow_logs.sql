{{ config(
    materialized = 'incremental',
    schema = 'internal_metrics',
    tags = ['airflow'],
    unique_key = 'task_key',
) }}

select
    task_id,
    dag_id,
    state,
    run_type,
    execution_date,
    start_date as dag_start_date,
    end_date as dag_end_date,
    {{ dbt_utils.generate_surrogate_key(['task_id', 'dag_id', 'execution_date']) }} as task_key
from 
    {{ source('airflow', 'tasks') }}