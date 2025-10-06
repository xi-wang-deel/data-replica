-- stg_dbt_artifacts__test_executions.sql

{{ config(
    materialized = 'view',
    schema = 'dbt_artifacts',
    tags = ['daily']
) }}

with final as (
    select
        command_invocation_id as invocation_id,
        null as schema,
        split_part(node_id, '.', 3) as model,
        node_id,
        status,
        run_started_at as dbt_run_started_at,
        query_completed_at as dbt_run_completed_at,
        total_node_runtime as total_run_time_seconds_dbt
    from {{ source('dbt_artifacts', 'test_executions') }}
)

select *
from final
