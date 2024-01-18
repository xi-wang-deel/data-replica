-- stg_airflow_deel__tasks.sql

{{
  config(
    materialized = 'view',
    schema = 'airflow_deel',
    tags = ['airflow']
  )
}}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['dag_id', 'execution_date']) }} as dag_key,
        dag_id,
        {{ dbt_utils.generate_surrogate_key(['dag_id', 'task_id', 'execution_date']) }} as task_key,
        task_id,
        run_type || '__' || to_variant(to_varchar(to_timestamp_ntz(execution_date), 'YYYY-MM-DD"T"HH24:MI:SS+00:00')) as run_id,
        {{ dbt_utils.generate_surrogate_key(['run_id', 'dag_id']) }} as run_key,

        -- Strings
        state as run_state,
        run_type,

        -- Numbers
        timestampdiff(minute, dag_start_date, dag_end_date) as run_time_mins,

        -- Booleans
        state not in ('success') as is_run_failed,
        state in ('success') as is_run_success,

        -- Timestamps
        execution_date as dag_executed_at,
        dag_start_date as dag_start_at,
        dag_end_date as dag_end_at

    from {{ ref('airflow_logs') }}

    where
        dag_id in (
            'weekly',
            'vitally',
            'quarterly',
            'monthly',
            'midnight',
            'jira',
            'gainsight',
            'deel_databases',
            'customer_support',
            'bi_daily'
        )
        and task_id ilike 'dbt_build%'
)

select *
from final
