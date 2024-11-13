select
    node_name,
    resource_type,
    database,
    schema,
    concat(database, '.', schema, '.', node_name) as full_table_name,
    iff(materialization_type = 'view', 'VIEW', 'TABLE') as snowflake_object_type
from transformation.stg_dbt_manifest_deel.stg_dbt_manifest_deel__nodes
where
    startswith(node_file_path, '{dbt_folder}')
    and resource_type in ('model', 'seed', 'snapshot')
qualify row_number() over (partition by full_table_name order by node_name) = 1;
