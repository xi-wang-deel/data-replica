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
    me.invocation_id,

    -- Model Info
    m.database,
    me.schema,
    me.model,
    m.folder,
    m.materialization,
    m.tags,

    -- Query Info
    dq.compute_cost,
    dq.warehouse_name,
    dq.warehouse_size,

    -- Timing
    me.total_run_time_seconds_dbt,
    dq.total_run_time_seconds_snowflake,
    dq.execution_time_seconds_snowflake,
    dq.compilation_time_seconds_snowflake,
    dq.queued_provisioning_time_seconds_snowflake,
    dq.queued_repair_time_seconds_snowflake,
    dq.queued_overload_time_seconds_snowflake,

    -- Snowflake Technical Info
    dq.bytes_scanned,
    dq.bytes_written,
    dq.rows_produced,
    dq.partitions_scanned,
    dq.partitions_total,
    dq.credits_used,

    -- Timestamps
    me.dbt_run_started_at,
    me.dbt_run_completed_at,
    dq.query_started_at,
    dq.query_completed_at

from model_executions as me
    join models as m
        on me.invocation_id = m.invocation_id
        and me.schema = m.schema
        and me.model = m.model
    left join dbt_queries as dq
        on me.invocation_id = dq.invocation_id
        and me.node_id = dq.node_id
