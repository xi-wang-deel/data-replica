-- fact_dbt_model_executions.sql

{{ config(
    schema = 'data_internal',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'table',
    tags = ['daily']
) }}

with final as (

    select

        -- IDs
        invocation_id,
        snowflake_query_id,

        -- Model Info
        database,
        schema,
        node_id,
        model,
        group_name,
        folder,
        materialization,
        tags,
        resource_type,
        depends_on_nodes,
        status,

        -- Query Info
        cloud_services_cost,
        compute_cost,
        warehouse_name,
        warehouse_size,

        -- Timing
        total_run_time_seconds_dbt,
        total_run_time_seconds_snowflake,
        execution_time_seconds_snowflake,
        compilation_time_seconds_snowflake,
        queued_provisioning_time_seconds_snowflake,
        queued_repair_time_seconds_snowflake,
        queued_overload_time_seconds_snowflake,

        -- Snowflake Technical Info
        bytes_scanned,
        bytes_written,
        rows_produced,
        partitions_scanned,
        partitions_total,
        cloud_services_credits_used,

        -- Timestamps
        dbt_run_started_at,
        dbt_run_completed_at,
        query_started_at,
        query_completed_at

    from {{ ref('int_dbt_model_executions') }}

)

select *
from final
