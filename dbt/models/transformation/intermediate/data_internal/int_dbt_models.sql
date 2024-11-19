-- int_dbt_models.sql

{{ config(
    materialized = 'table',
    schema = 'data_internal',
    tags = ['dbt_manifest']
) }}

with model_nodes as (
    select
        *,
        iff((
            node_file_path like 'models/analytics/marts%'
            or node_file_path like 'models/transformation/intermediate%'
            or node_file_path like 'models/transformation/staging%'
        ), split_part(split_part(node_file_path, '/', 3), '/', 1), null) as parent_directory,
        iff(parent_directory is not null, split_part(split_part(node_file_path, '/', 4), '/', 1), null) as sub_directory,
        array_size(depends_on['nodes']) as num_model_dependencies,
        iff((
            parent_directory = 'staging'
            or num_model_dependencies > 1
        ), true, false) as is_testing_required, -- todo: temp solution, should alter to using 'JOIN' keyword in compiled_sql
        depends_on['nodes'] as model_dependencies,
        database || '.' || schema || '.' || node_name as table_reference
    from {{ ref('stg_dbt_manifest_deel__nodes') }}
    where
        resource_type = 'model'
        and parent_directory is not null
),

dbt_groups as (
    select *
    from {{ ref('stg_dbt_manifest_deel__groups') }}
),

child_model_nodes as (
    select
        node_id,
        count(distinct child_node_id) as num_child_references,
        listagg(distinct child_name_name, ', ') as child_references
    from {{ ref('stg_dbt_manifest_deel__child_map') }}
    where child_node_resource_type = 'model'
    group by 1
),

int_dbt_model_columns as (
    select
        table_reference,
        count_if(is_column_active = true) as num_columns,
        count_if(is_column_active = false and is_column_defined = true) as num_columns_overdefined,
        count_if(is_column_active = true and is_column_defined = true) as num_columns_defined,
        count_if(is_column_active = true and is_column_defined = false) as num_columns_undefined,
        count_if(is_column_active = true and is_column_described = true) as num_columns_described,
        count_if(is_column_active = true and is_column_described = false) as num_columns_undescribed,
        boolor_agg(is_primary_key_tested = true) as is_primary_key_tested
    from {{ ref('int_dbt_model_columns') }}
    group by 1
),

final as (
    select
        -- IDs
        mn.node_id,
        dg.slack_group_id,

        -- Strings
        dg.group_name,
        mn.parent_directory,
        mn.sub_directory,
        mn.database,
        mn.schema,
        mn.table_reference,
        mn.node_name as model,
        mn.resource_type,
        mn.materialization_type,
        mn.description,

        -- Numbers
        coalesce(mn.num_model_dependencies, 0) as num_model_dependencies,
        coalesce(cmn.num_child_references, 0) as num_child_references,
        coalesce(dmc.num_columns, 0) as num_columns,
        coalesce(dmc.num_columns_overdefined, 0) as num_columns_overdefined,
        coalesce(dmc.num_columns_defined, 0) as num_columns_defined,
        coalesce(dmc.num_columns_described, 0) as num_columns_described,
        coalesce(dmc.num_columns_undescribed, 0) as num_columns_undescribed,
        coalesce(dmc.num_columns_undefined, 0) as num_columns_undefined,

        -- Booleans
        mn.is_testing_required,
        coalesce(dmc.is_primary_key_tested, false) as is_primary_key_tested,
        mn.is_described,
        dg.group_name is not null as is_group_assigned,

        -- Timestamps
        mn.created_at,

        -- Semi-structured data
        mn.model_dependencies,
        cmn.child_references,
        mn.sources,
        mn.tags
    from
        model_nodes as mn
        left join int_dbt_model_columns as dmc
            on mn.table_reference = dmc.table_reference
        left join dbt_groups as dg
            on mn.group_name = dg.group_name
        left join child_model_nodes as cmn
            on mn.node_id = cmn.node_id
)

select *
from final
