{{ config(
    schema = "admin",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["daily"]
) }}

with model_executions as (
    select * from {{ ref('stg_dbt_artifacts__model_executions') }}
),

snapshot_executions as (
    select * from {{ ref('stg_dbt_artifacts__snapshot_executions') }}
),

models as (
    select
        *,
        'model' as resource_type
    from {{ ref('stg_dbt_artifacts__models') }}
),

snapshots as (
    select
        *,
        'snapshot' as resource_type
    from {{ ref('stg_dbt_artifacts__snapshots') }}
),

executions as (
    select * from model_executions
    union
    select * from snapshot_executions
),

models_snapshots as (
    select * from models
    union
    select * from snapshots
),

dbt_queries as (
    select
        dbt_invocation_id as invocation_id,
        dbt_node_id as node_id,
        max(warehouse_name) as warehouse_name,
        min(warehouse_size) as warehouse_size,
        sum(compute_cost) as compute_cost,
        sum(total_elapsed_time_ms) / 1000.0 as total_run_time_seconds_snowflake,
        sum(execution_time_ms) / 1000.0 as execution_time_seconds_snowflake,
        sum(compilation_time_ms) / 1000.0 as compilation_time_seconds_snowflake,
        sum(queued_provisioning_time_ms) / 1000.0 as queued_provisioning_time_seconds_snowflake,
        sum(queued_repair_time_ms) / 1000.0 as queued_repair_time_seconds_snowflake,
        sum(queued_overload_time_ms) / 1000.0 as queued_overload_time_seconds_snowflake,
        sum(bytes_scanned) as bytes_scanned,
        sum(bytes_written) as bytes_written,
        sum(rows_produced) as rows_produced,
        sum(partitions_scanned) as partitions_scanned,
        sum(partitions_total) as partitions_total,
        sum(credits_used_cloud_services) as credits_used,
        min(start_time) as query_started_at,
        max(end_time) as query_completed_at
    from {{ ref('dbt_queries') }}
    group by 1,2
)

select
    -- IDs
    executions.invocation_id,

    -- Model Info
    models_snapshots.database,
    executions.schema,
    executions.model,
    models_snapshots.folder,
    models_snapshots.materialization,
    models_snapshots.tags,
    models_snapshots.resource_type,
    models_snapshots.depends_on_nodes,

    -- Query Info
    dbt_queries.compute_cost,
    dbt_queries.warehouse_name,
    dbt_queries.warehouse_size,

    -- Timing
    executions.total_run_time_seconds_dbt,
    dbt_queries.total_run_time_seconds_snowflake,
    dbt_queries.execution_time_seconds_snowflake,
    dbt_queries.compilation_time_seconds_snowflake,
    dbt_queries.queued_provisioning_time_seconds_snowflake,
    dbt_queries.queued_repair_time_seconds_snowflake,
    dbt_queries.queued_overload_time_seconds_snowflake,

    -- Snowflake Technical Info
    dbt_queries.bytes_scanned,
    dbt_queries.bytes_written,
    dbt_queries.rows_produced,
    dbt_queries.partitions_scanned,
    dbt_queries.partitions_total,
    dbt_queries.credits_used,

    -- Timestamps
    executions.dbt_run_started_at,
    executions.dbt_run_completed_at,
    dbt_queries.query_started_at,
    dbt_queries.query_completed_at

from executions

    join models_snapshots
        on executions.invocation_id = models_snapshots.invocation_id
        and executions.schema = models_snapshots.schema
        and executions.model = models_snapshots.model

    left join dbt_queries
        on executions.invocation_id = dbt_queries.invocation_id
        and executions.node_id = dbt_queries.node_id
