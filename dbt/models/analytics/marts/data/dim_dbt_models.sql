-- dim_dbt_models.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_internal',
    tags = ['dbt_manifest']
) }}

with final as (
    select
        -- IDs
        node_id,
        group_name,
        slack_group_id,

        -- Strings
        description,
        table_reference,
        parent_directory,
        sub_directory,
        database,
        schema,
        model,
        resource_type,
        materialization_type,

        -- Numbers
        num_model_dependencies,
        num_child_references,
        num_columns,
        num_columns_overdefined,
        num_columns_defined,
        num_columns_undefined,
        num_columns_described,
        num_columns_undescribed,

        -- Booleans
        is_group_assigned,
        is_testing_required,
        is_primary_key_tested,
        is_described,

        -- Timestamps
        created_at,

        -- Semi-structured data
        model_dependencies,
        child_references,
        sources,
        tags
    from {{ ref('int_dbt_models') }}
)

select *
from final
