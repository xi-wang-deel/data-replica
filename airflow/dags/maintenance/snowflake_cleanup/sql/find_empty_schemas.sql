with empty_schemas
as (
select sch.catalog_name, sch.schema_name, concat_ws('.', sch.catalog_name, sch.schema_name) as full_schema_name
from {db}.information_schema.schemata as sch
    left join {db}.information_schema.tables as tbl on sch.schema_name = tbl.table_schema
    left join {db}.information_schema.procedures as proc on proc.procedure_schema = sch.schema_name
    left join {db}.information_schema.functions as func on func.function_schema = sch.schema_name
    left join {db}.information_schema.streamlits as stl on stl.streamlit_schema = sch.schema_name
    left join {db}.information_schema.sequences as seq on seq.sequence_schema = sch.schema_name
    left join {db}.information_schema.git_repositories as git on git.git_repository_schema = sch.schema_name
    left join {db}.information_schema.file_formats as ff on ff.file_format_schema = sch.schema_name
    left join {db}.information_schema.semantic_tables as semt on semt.semantic_view_schema = sch.schema_name
    left join {db}.information_schema.stages as stg on stg.stage_schema = sch.schema_name
    
where sch.schema_name not in ('PUBLIC', 'INFORMATION_SCHEMA')
and sch.schema_name not ilike '%__empty_drop_on_%'
and tbl.table_name is null
and proc.procedure_name is null
and func.function_name is null
and stl.streamlit_name is null
and seq.sequence_name is null
and git.git_repository_name is null
and ff.file_format_name is null
and semt.semantic_view_name is null
and stg.stage_name is null
) 
select es.*
from empty_schemas as es 
left join {analytics_db}.public.all_schema_objects as t on t.database_name = es.catalog_name
                                            and t.schema_name = es.schema_name
where t.schema_name is null;
