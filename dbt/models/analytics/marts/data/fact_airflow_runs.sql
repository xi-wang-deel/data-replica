-- fact_airflow_runs

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_internal',
    tags = ['daily']
) }}

with airflow_tasks as (
    select *
    from {{ ref('stg_airflow_deel__tasks') }}
),

airflow_errors as (
    select *
    from {{ ref('stg_airflow_deel__dbt_log_parser') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['e.error_key', 't.dag_key']) }} as unique_key,
        t.dag_key,
        t.dag_id,
        t.run_key,
        t.task_id,
        e.error_key,
        e.slack_id,
        t.run_state,
        t.run_type,
        e.error_type,
        e.error_owner,
        e.error_status,
        e.error_message,
        e.error_path,
        t.run_time_mins,
        e.error_result,
        t.is_run_failed,
        t.is_run_success,
        e.is_model_error,
        e.is_test_error,
        e.is_test_warning,
        e.is_test_failure,
        t.dag_executed_at,
        t.dag_start_at,
        t.dag_end_at
    from
        airflow_tasks as t
        left join airflow_errors as e
            on t.run_key = e.run_key
)

select *
from final
