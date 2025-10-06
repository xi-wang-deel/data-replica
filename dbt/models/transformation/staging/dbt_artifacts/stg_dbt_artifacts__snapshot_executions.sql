-- stg_dbt_artifacts__snapshot_executions.sql

{{ config(
    materialized = 'view',
    schema = 'dbt_artifacts',
    tags = ['daily']
) }}

with final as (
    select
        command_invocation_id as invocation_id,
        schema,
        name as snapshot,
        node_id,
        status,
        run_started_at as dbt_run_started_at,
        query_completed_at as dbt_run_completed_at,
        total_node_runtime as total_run_time_seconds_dbt
    from {{ source('dbt_artifacts', 'snapshot_executions') }}
)

select *
from final
