{{ config(
    materialized = 'incremental',
    transient = false,
    schema = 'dbt_internal_metrics',
    tags = ['airflow'],
    unique_key = ['task_key', 'map_index'] ,
    on_schema_change='append_new_columns'
) }}

select
    task_id,
    dag_id,
    dbt_invocation_id,
    state,
    run_type,
    execution_date,
    start_date as dag_start_date,
    end_date as dag_end_date,
    {{ dbt_utils.generate_surrogate_key(['task_id', 'dag_id', 'execution_date']) }} as task_key,
    run_id,
    coalesce(map_index, -1) as map_index,
    task_start_date,
    task_end_date,
    duration,
    try_number,
    max_tries,
    operator,
    {{ dbt_utils.generate_surrogate_key(['task_id', 'dag_id', 'run_id', 'map_index']) }} as task_key_new
from
    {{ source('airflow', 'tasks') }}
