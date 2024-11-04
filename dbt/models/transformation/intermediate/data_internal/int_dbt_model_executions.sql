-- int_dbt_model_executions.sql

{{ config(
    schema = 'data_internal',
    materialized = 'table',
    tags = ['daily'],
    snowflake_warehouse = 'TRANSFORMING_S'
) }}

with model_executions as (
    select * from {{ ref('stg_dbt_artifacts__model_executions') }}
),

models as (
    select
        *,
        'model' as resource_type
    from {{ ref('stg_dbt_artifacts__models') }}
    where materialization in ('table', 'incremental', 'view')
),

manifest_nodes as (
    select
        node_id,
        group_name
    from {{ ref('stg_dbt_manifest_deel__nodes') }}
),

snapshot_executions as (
    select * from {{ ref('stg_dbt_artifacts__snapshot_executions') }}
),

snapshots as (
    select
        *,
        'snapshot' as resource_type
    from {{ ref('stg_dbt_artifacts__snapshots') }}
),

test_executions as (
    select * from {{ ref('stg_dbt_artifacts__test_executions') }}
),

tests as (
    select
        *,
        'test' as resource_type
    from {{ ref('stg_dbt_artifacts__tests') }}
),

executions as (
    select * from model_executions
    union
    select * from snapshot_executions
    union
    select * from test_executions
),

dbt_dims as (
    select * from models
    union
    select * from snapshots
    union
    select * from tests
),

dbt_queries as (
    select
        *,
        first_value(case
            when query_type in ('SELECT', 'CREATE_TABLE_AS_SELECT', 'CREATE_VIEW')
                then query_id
        end ignore nulls)
            over (
                partition by dbt_invocation_id, dbt_node_id
                order by execution_time_ms desc
            ) as snowflake_query_id
    from {{ ref('dbt_queries') }}
),

dbt_queries_aggregated as (
    select
        dbt_invocation_id as invocation_id,
        dbt_node_id as node_id,
        max(snowflake_query_id) as snowflake_query_id,
        max(warehouse_name) as warehouse_name,
        max(warehouse_id) as warehouse_id,
        min(warehouse_size) as warehouse_size,
        sum(compute_cost) as compute_cost,
        sum(cloud_services_cost) as cloud_services_cost,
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
        sum(credits_used_cloud_services) as cloud_services_credits_used,
        min(start_time) as query_started_at,
        max(end_time) as query_completed_at
    from dbt_queries
    group by 1, 2
)

select
    -- IDs
    {{ dbt_utils.generate_surrogate_key(['executions.invocation_id', 'executions.node_id']) }} as unique_key,
    executions.invocation_id,
    dbt_queries_aggregated.snowflake_query_id,

    -- Model Info
    dbt_dims.database,
    executions.schema,
    executions.node_id,
    dbt_dims.model,
    manifest_nodes.group_name,
    dbt_dims.folder,
    dbt_dims.materialization,
    dbt_dims.tags,
    dbt_dims.resource_type,
    dbt_dims.depends_on_nodes,
    executions.status,

    -- Query Info
    -- Note: Cloud Services appears to be very understated in the source data, ~80%, so we calculate based on Credits
    -- Used instead (about 30% lower than actuals). As far as we can tell our cost per credit is $2.6
    dbt_queries_aggregated.cloud_services_credits_used * 2.6 as cloud_services_cost,
    dbt_queries_aggregated.compute_cost,
    dbt_queries_aggregated.warehouse_name,
    dbt_queries_aggregated.warehouse_size,

    -- Timing
    executions.total_run_time_seconds_dbt,
    dbt_queries_aggregated.total_run_time_seconds_snowflake,
    dbt_queries_aggregated.execution_time_seconds_snowflake,
    dbt_queries_aggregated.compilation_time_seconds_snowflake,
    dbt_queries_aggregated.queued_provisioning_time_seconds_snowflake,
    dbt_queries_aggregated.queued_repair_time_seconds_snowflake,
    dbt_queries_aggregated.queued_overload_time_seconds_snowflake,

    -- Snowflake Technical Info
    dbt_queries_aggregated.bytes_scanned,
    dbt_queries_aggregated.bytes_written,
    dbt_queries_aggregated.rows_produced,
    dbt_queries_aggregated.partitions_scanned,
    dbt_queries_aggregated.partitions_total,
    dbt_queries_aggregated.cloud_services_credits_used,

    -- Timestamps
    executions.dbt_run_started_at,
    executions.dbt_run_completed_at,
    dbt_queries_aggregated.query_started_at,
    dbt_queries_aggregated.query_completed_at

from executions

    inner join dbt_dims
        on
            executions.invocation_id = dbt_dims.invocation_id
            and executions.node_id = dbt_dims.node_id

    left join dbt_queries_aggregated
        on
            executions.invocation_id = dbt_queries_aggregated.invocation_id
            and executions.node_id = dbt_queries_aggregated.node_id

    left join manifest_nodes
        on executions.node_id = manifest_nodes.node_id
