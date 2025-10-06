select
    node_name,
    node_alias,
    resource_type,
    database,
    schema,
    concat(database, '.', schema, '.', coalesce(node_alias, node_name)) as full_table_name,
    iff(materialization_type = 'view', 'VIEW', 'TABLE') as snowflake_object_type,
    node_file_path
from transformation.stg_dbt_manifest_deel.stg_dbt_manifest_deel__nodes
where
    true
    and resource_type in ('model', 'seed', 'snapshot')
    and regexp_like(node_file_path, '{dbt_model_selector_regexp}')
qualify row_number() over (partition by full_table_name order by node_name) = 1;
