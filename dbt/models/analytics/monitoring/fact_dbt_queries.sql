{{ config(
    schema = "admin",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["daily"]
) }}

with model_executions as (
    select * from {{ ref('stg_dbt_artifacts__model_executions') }}
),

models as (
    select * from {{ ref('stg_dbt_artifacts__models') }}
),

dbt_queries as (
    select
        dbt_invocation_id as invocation_id,
        dbt_node_id as node_id,
        max(case when warehouse_name is not null then warehouse_name end) warehouse_name,
        max(case when warehouse_size is not null then warehouse_size end) warehouse_size,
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
    model_executions.invocation_id,

    -- Model Info
    models.database,
    model_executions.schema,
    model_executions.model,
    models.folder,
    models.materialization,
    models.tags,

    -- Query Info
    dbt_queries.compute_cost,
    dbt_queries.warehouse_name,
    dbt_queries.warehouse_size,

    -- Timing
    model_executions.total_run_time_seconds_dbt,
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
    model_executions.dbt_run_started_at,
    model_executions.dbt_run_completed_at,
    dbt_queries.query_started_at,
    dbt_queries.query_completed_at

from model_executions
    join models
        on model_executions.invocation_id = models.invocation_id
        and model_executions.schema = models.schema
        and model_executions.model = models.model
    left join dbt_queries
        on model_executions.invocation_id = dbt_queries.invocation_id
        and model_executions.node_id = dbt_queries.node_id
