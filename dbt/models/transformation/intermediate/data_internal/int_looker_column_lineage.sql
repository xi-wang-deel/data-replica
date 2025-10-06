-- int_looker_column_lineage

{{ config(
    materialized = 'table',
    schema = 'data_internal',
    tags = ['daily']
) }}

with recursive extracted_values_from_field_sql as (-- Recursive CTE to get all fields references in the lookml sql
    select
        model_name,
        explore_name,
        view_name,
        view_original_name,
        snowflake_source_table,
        field_full_name,
        field_original_full_name,
        field_name,
        field_sql as original_sql,
        regexp_substr(field_sql, '\\${([^}]+)}', 1, 1, 'i', 1) as extracted_value,
        regexp_replace(field_sql, '\\${([^}]+)}', '', 1, 1, 'i') as remaining_sql,
        1 as recursion_depth
    from {{ ref('int_looker_model_explores_views_fields') }}
    where position('${' in field_sql) > 0

    union all

    select
        model_name,
        explore_name,
        view_name,
        view_original_name,
        snowflake_source_table,
        field_full_name,
        field_original_full_name,
        field_name,
        remaining_sql as original_sql,
        regexp_substr(remaining_sql, '\\${([^}]+)}', 1, 1, 'i', 1) as extracted_value,
        regexp_replace(remaining_sql, '\\${([^}]+)}', '', 1, 1, 'i') as remaining_sql,
        recursion_depth + 1 as recursion_depth
    from extracted_values_from_field_sql
    where
        position('${' in remaining_sql) > 0
        and recursion_depth < 100 -- limit to 100 iterations
),

unnested_values as (-- CTE to unnest into rows and clean all the extracted values
    select distinct
        ext.view_original_name,
        ext.snowflake_source_table,
        --field_full_name,
        ext.field_original_full_name,
        ext.field_name,
        case
            when position('.' in ext.extracted_value) = 0 then concat(ext.view_original_name, '.') || ext.extracted_value
            else ext.extracted_value end
            as lookml_path,
        vf.field_original_full_name as lookml_sql_path_field_original_full_name
    from extracted_values_from_field_sql as ext
        left join {{ ref('int_looker_model_explores_views_fields') }} as vf
            on lookml_path = vf.field_full_name
),

adding_snowflake_lineage as (-- CTE to join the snowflake source to lookml referenced fields
    select
        uv.view_original_name,
        --uv.field_full_name,
        uv.field_original_full_name,
        uv.field_name,
        coalesce(uv.snowflake_source_table, cl.table_reference) as snowflake_source_table,
        uv.lookml_sql_path_field_original_full_name as lookml_path,
        cl.column_name as column_name,
        cl.table_reference as dbt_table_reference,
        cl.is_sensitive as dbt_is_field_sensitive,
        cl.paths as dbt_field_paths,
        cl.source_nodes as dbt_field_source_nodes,
        cl.source_tables as dbt_field_source_table

    from unnested_values as uv
        left join {{ ref('int_snowflake_column_lineage_paths') }} as cl
            on
                uv.snowflake_source_table = lower(cl.table_reference)
                and uv.field_name = lower(cl.column_name)
    group by all
),

one_level_deeper as (--This CTE handles lookml fields that reference fields two levels down, ensuring comprehensive lineage tracing
    select
        cl.view_original_name,
        cl.field_original_full_name,
        cl.field_name,
        coalesce(ad.lookml_path, cl.lookml_path) as lookml_paths,
        lower(coalesce(cl.column_name, ad.column_name)) as column_name,
        lower(coalesce(cl.dbt_table_reference, ad.dbt_table_reference)) as dbt_table_references,
        coalesce(cl.dbt_is_field_sensitive, ad.dbt_is_field_sensitive) as dbt_is_field_sensitive,
        coalesce(cl.dbt_field_paths, ad.dbt_field_paths) as dbt_field_paths,
        coalesce(cl.dbt_field_source_nodes, ad.dbt_field_source_nodes) as dbt_field_source_nodes,
        coalesce(cl.dbt_field_source_table, ad.dbt_field_source_table) as dbt_field_source_table
    from
        adding_snowflake_lineage as cl
        left join adding_snowflake_lineage as ad
            on
                cl.lookml_path = ad.field_original_full_name
                and cl.column_name is null
    where lookml_paths is not null and dbt_table_references is not null
    {{ dbt_utils.group_by(n=10) }} --noqa
),

final as (--CTE to create object to pair lookml field with snowflake lineage
    select
        {{ dbt_utils.generate_surrogate_key(['b.view_original_name', 'b.field_original_full_name']) }} as pk,
        b.view_original_name,
        b.field_original_full_name,
        array_agg(object_construct(b.lookml_paths, b.dbt_table_references)) as aggregated_table_references,
        array_unique_agg(object_construct(b.lookml_paths, b.dbt_field_paths)) as aggregated_json_paths,
        array_agg(object_construct(b.lookml_paths, b.dbt_field_source_nodes)) as aggregated_json_source_nodes,
        array_agg(object_construct(b.lookml_paths, b.dbt_field_source_table)) as aggregated_json_source_table,
        boolor_agg(b.dbt_is_field_sensitive) as aggregated_is_field_sensitive
    from
        one_level_deeper as b
    group by 1, 2, 3
)

select *
from final
