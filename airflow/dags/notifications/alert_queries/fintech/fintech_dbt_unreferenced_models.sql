-- fintech_dbt_unreferenced_models

select
    s.node_name as table_name,
    s.database,
    s.schema,
    s.node_file_path as path
from transformation.stg_dbt_manifest_deel.stg_dbt_manifest_deel__nodes as s
    left join transformation.stg_dbt_manifest_deel.stg_dbt_manifest_deel__nodes as dependency
        on dependency.depends_on ilike concat('%',s.NODE_ID , '%')
where
    s.schema in ('finance', 'payments', 'treasury','fintech')
    and dependency.node_id is null
