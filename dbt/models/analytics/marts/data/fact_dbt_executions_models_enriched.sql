-- fact_dbt_executions_models_enriched.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_internal',
    tags = ['daily']
) }}

with final as (
    select
        unique_key,
        dag_id,
        invocation_id,
        node_id,
        model,
        database,
        schema,
        group_name,
        resource_type,
        execution_status,
        error_message,
        error_result,
        total_run_time_seconds_dbt,
        total_invocation_run_time_seconds_dbt,
        is_model_success,
        is_invocation_success,
        has_failing_tests,
        invocation_started_at,
        invocation_completed_at,
        model_started_at,
        model_completed_at,
        tags
    from {{ ref('int_dbt_executions_enriched') }}
)

select *
from final
