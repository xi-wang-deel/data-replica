{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'internal_metrics',
    tags = ['airflow'],
    enabled = false
) }}

with running as (
    select task_key
    from {{ ref('airflow_logs') }}
    where state not in ('success', 'removed', 'skipped', 'failed')
)

select
    l.dag_id,
    l.execution_date,
    count(*) as task_count,
    count_if(l.state = 'failed') = 0 as is_successful_dag
from {{ ref('airflow_logs') }} l
where not exists (select 1 from running where task_key = l.task_key)
group by
    1, 2
