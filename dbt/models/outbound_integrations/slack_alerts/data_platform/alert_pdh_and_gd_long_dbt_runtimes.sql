-- alert_pdh_and_gd_long_dbt_runtimes.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with recent_executions as (
    select
        n.node_name,
        round(ex.total_run_time_seconds_snowflake / 60) as run_time_minutes,
        ex.snowflake_query_id,
        ex.warehouse_name,
        ex.warehouse_size
    from {{ ref('fact_dbt_model_executions') }} as ex
        inner join {{ ref('stg_dbt_manifest_deel__nodes') }} as n on ex.node_id = n.node_id
    where
        true
        and n.resource_type = 'model'
        and ex.status = 'success'
        and ex.dbt_run_started_at >= current_date - interval '7 days'
        and (array_contains('product_data_hub'::variant, ex.tags) or array_contains('golden_deel'::variant, ex.tags))
)

select
    node_name,
    max(run_time_minutes) as max_runtime,
    round(avg(run_time_minutes)) as avg_runtime,
    max_by(snowflake_query_id, run_time_minutes) as snowflake_query_id,
    max_by(warehouse_name, run_time_minutes) as warehouse_name,
    max_by(warehouse_size, run_time_minutes) as warehouse_size
from recent_executions
group by node_name
having avg_runtime > 22
