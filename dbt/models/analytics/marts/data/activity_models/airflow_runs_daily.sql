-- airflow_runs_daily.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_internal',
    tags = ['daily']
) }}

with airflow_runs as (
    select *
    from {{ ref('fact_airflow_runs') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['date_trunc(day, dag_executed_at)', 'dag_id', 'run_key']) }} as unique_key,
        date_trunc(day, dag_executed_at) as date,
        dag_id,
        run_key,
        round(avg(iff(is_run_success = true, run_time_mins, null)), 2) as run_time_mins,
        count(distinct dag_id) as runs,
        count(distinct iff(is_run_success = true, dag_id, null)) as runs_success,
        count(distinct iff(is_run_failed = true, dag_id, null)) as runs_failed,
        count(distinct error_key) as errors,
        count(distinct iff(is_model_error = true, error_key, null)) as model_errors,
        count(distinct iff(is_test_error = true, error_key, null)) as test_errors,
        count(distinct iff(is_test_warning = true, error_key, null)) as test_warnings,
        count(distinct iff(is_test_failure = true, error_key, null)) as test_failures
    from airflow_runs
    group by all
)

select *
from final
