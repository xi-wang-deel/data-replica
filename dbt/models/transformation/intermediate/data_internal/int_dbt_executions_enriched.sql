-- int_dbt_executions_enriched

{{ config(
    schema = 'data_internal',
    materialized = 'table',
    tags = ['daily']
) }}

with executions as (
    select
        *
        exclude node_id,
        iff(resource_type = 'test', 'test.snowflake.' || model, node_id) as node_id -- todo: move this upstream
    from {{ ref('int_dbt_model_executions') }}
    where
        dbt_run_started_at >= date_trunc(month, current_date) - interval '3 months'
        and (database is null or lower(database) in (
            'data_science',
            'customer_analytics_reporting',
            'analytics',
            'transformation',
            'raw',
            'people_analytics',
            'outbound_integrations'
        ))
),

invocation_tags as ( -- todo: this is a proxy for dag assignment, we will not include this in the final version and add a join to airflow tasks
    select
        invocation_id,
        tags
    from executions
    where resource_type in ('model')
),

exploded_data as (
    -- unnest tags for each row into individual tag entries
    select
        it.invocation_id,
        tag.value::varchar as tag
    from
        invocation_tags as it,
        lateral flatten(input => it.tags) as tag
),

tag_counts as (
    -- count each unique tag's occurrences within each invocation_id
    select
        invocation_id,
        tag,
        count(*) as tag_count
    from exploded_data
    group by 1, 2
),

invocation_counts as (
    -- count total rows per invocation_id
    select
        invocation_id,
        count(*) as row_count
    from invocation_tags
    group by 1
),

invocation_with_tags as (
    -- join to find tags that appear in all rows for each invocation_id
    select
        t.invocation_id,
        t.tag
    from
        tag_counts as t
        inner join invocation_counts as i
            on t.invocation_id = i.invocation_id
    where t.tag_count = i.row_count
),

invocations_with_single_tag as (
    select
        invocation_id,
        listagg(tag)::varchar as invocation_custom_tag,
        count(*) as count_tags
    from invocation_with_tags
    group by 1
    having count_tags = 1
),
------------ end of proxy for dag

parent_mapping as ( -- todo: update this to use a historical perspective
    select
        *,
        'test.snowflake.' || split_part(node_id, '.', 3) as node_id_cleaned
    from {{ ref('stg_dbt_manifest_deel__parent_map') }}
    where
        node_resource_type = 'test'
        and parent_node_resource_type in ('model', 'snapshot')

),

manifest_nodes as ( -- todo: update this to use a historical perspective
    select *
    from {{ ref('stg_dbt_manifest_deel__nodes') }}
),

errors as (
    select *
    from {{ ref('stg_airflow_deel__dbt_log_parser') }}
    where
        start_date >= date_trunc(month, current_date) - interval '3 months'
        and invocation_id is not null
),

executions_enriched as (
    select
        {{ dbt_utils.generate_surrogate_key(['dme.invocation_id', 'dme.node_id', 'coalesce(parent.node_name, dme.model)']) }} as unique_key,
        iwst.invocation_custom_tag as dag_id,
        dme.invocation_id,
        dme.node_id,
        coalesce(parent.node_id, dme.node_id) as parent_node_id,
        coalesce(parent.node_name, dme.model) as model,
        coalesce(parent.database, lower(dme.database)) as database,
        coalesce(parent.schema, lower(dme.schema)) as schema,
        coalesce(parent.group_name, node.group_name) as group_name,
        dme.resource_type,
        dme.status as execution_status,
        errors.error_status,
        errors.error_type,
        errors.error_result,
        errors.error_message,
        dme.total_run_time_seconds_dbt,
        dme.dbt_run_started_at as invocation_started_at,
        dme.dbt_run_completed_at as invocation_completed_at,
        dme.query_started_at as model_started_at,
        dme.query_completed_at as model_completed_at,
        dme.tags
    from executions as dme
        left join errors
            on
                dme.invocation_id = errors.invocation_id
                and dme.node_id = errors.node_id
        left join invocations_with_single_tag as iwst
            on dme.invocation_id = iwst.invocation_id
        left join manifest_nodes as node
            on dme.node_id = node.node_id
        left join parent_mapping as pm
            on
                dme.node_id = pm.node_id_cleaned
                and dme.resource_type = 'test'
        left join manifest_nodes as parent
            on
                pm.parent_node_id = parent.node_id
                and dme.resource_type = 'test'

),

invocation_status as (
    select
        invocation_id,
        -- returns 1 if all statuses are success or pass
        min(execution_status in ('success', 'pass', 'warn'))::boolean as is_invocation_success
    from executions_enriched
    group by all
),

model_status as (
    select
        invocation_id,
        model,
        -- returns 1 if all statuses are success or pass
        min(execution_status in ('success', 'pass', 'warn'))::boolean as is_model_success,
        count_if(execution_status = 'fail' and resource_type = 'test') as num_tests_fail
    from executions_enriched
    group by all
),

final as (
    select
        execs.unique_key,
        execs.dag_id,
        execs.invocation_id,
        execs.node_id,
        execs.model,
        execs.database,
        execs.schema,
        execs.group_name,
        execs.resource_type,
        execs.execution_status,
        execs.error_result,
        execs.error_message,
        execs.total_run_time_seconds_dbt,
        model_status.is_model_success,
        invocation_status.is_invocation_success,
        max(model_status.num_tests_fail > 0) over (partition by execs.invocation_id, execs.model) as has_failing_tests,
        execs.invocation_started_at,
        execs.invocation_completed_at,
        execs.model_started_at,
        execs.model_completed_at,
        execs.tags
    from executions_enriched as execs
        left join invocation_status
            on execs.invocation_id = invocation_status.invocation_id
        left join model_status
            on
                execs.invocation_id = model_status.invocation_id
                and execs.model = model_status.model
)

select * from final
