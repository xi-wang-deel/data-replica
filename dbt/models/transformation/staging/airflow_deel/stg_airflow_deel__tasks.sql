-- stg_airflow_deel__tasks.sql

{{
  config(
    materialized = 'view',
    schema = 'airflow_deel',
    tags = ['airflow']
  )
}}

with airflow_tasks as (
    select
        -- IDs
        case
            when dag_id = 'weekly' then 'dbt_weekly'
            when dag_id = 'monthly' then 'dbt_monthly'
            when dag_id = 'quarterly' then 'dbt_quarterly'
            when dag_id = 'jira' then 'dbt_jira'
            when dag_id = 'gainsight' then 'dbt_gainsight'
            when dag_id = 'customer_support' then 'dbt_core_customer_support'
            when dag_id = 'bi_daily' then 'dbt_bi_daily'
            when dag_id = 'deel_databases' then 'dbt_core_deel_database'
            when dag_id = 'midnight' then 'dbt_core_midnight'
            else dag_id
        end as dag_id_cleaned,
        {{ dbt_utils.generate_surrogate_key(['dag_id_cleaned', 'execution_date']) }} as dag_key,
        task_key,
        task_id,
        run_type || '__' || to_variant(to_varchar(to_timestamp_ntz(execution_date), 'YYYY-MM-DD"T"HH24:MI:SS+00:00')) as run_id,
        {{ dbt_utils.generate_surrogate_key(['run_id', 'dag_id_cleaned']) }} as run_key,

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
        dag_id_cleaned in (
            'dbt_weekly',
            'dbt_quarterly',
            'dbt_monthly',
            'dbt_jira',
            'dbt_gainsight',
            'dbt_core_customer_support',
            'dbt_bi_daily',
            'dbt_core_deel_database',
            'dbt_core_midnight'
        )
        and task_id ilike 'dbt_build%'
        and date_trunc(day, dag_start_date) != '2024-4-25' -- remove day where we migrated naming conventions
),

final as (
    select

        -- IDs
        dag_id_cleaned as dag_id,
        dag_key,
        task_key,
        task_id,
        run_id,
        run_key,

        -- Strings
        run_state,
        run_type,

        -- Numbers
        run_time_mins,

        -- Booleans
        is_run_failed,
        is_run_success,

        -- Timestamps
        dag_executed_at,
        dag_start_at,
        dag_end_at
    from airflow_tasks
)

select *
from final
