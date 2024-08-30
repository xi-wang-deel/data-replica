-- int_snowflake_column_lineage_paths.sql

{{ config(
    materialized = 'table',
    schema = 'data_internal',
    tags = ['daily']
) }}

with edgelist as (

    select
        *,
        substring(source, 1, regexp_instr(source, '[.][^.]*$') - 1) as source_table,
        substring(target, 1, regexp_instr(target, '[.][^.]*$') - 1) as target_table
    from {{ ref('int_snowflake_column_lineage_edgelist') }}

),

-- Recursive CTE to consolidate full column lineage
network_cte as (
    select
        null as source,
        a.source as target,
        a.source_table_reference as table_reference,
        a.source_column as column_name,
        a.source as path,
        a.source_table as table_path,
        1 as depth,
        a.is_sensitive
    from edgelist as a
        left join edgelist as b
            on a.source = b.target
    where b.target is null

    union all

    select
        e.source,
        e.target,
        e.target_table_reference as table_reference,
        e.target_column as column_name,
        cte.path || ' -> ' || e.target as path,
        cte.table_path || ' -> ' || e.target_table as table_path,
        cte.depth + 1 as depth,
        cte.is_sensitive
    from network_cte as cte
        inner join edgelist as e
            on
                cte.target = e.source
                and cte.path not like '%' || e.target || ' -> %'

),

-- If columns are created from 2 or more sources, consolidate all possible paths into a list
final as (
    select
        upper(table_reference || '.' || column_name) as column_reference,
        target as node,
        table_reference,
        column_name,
        array_unique_agg(path) as paths,
        array_unique_agg(split(path, ' -> ')[0]) as source_nodes,
        array_unique_agg(case when is_sensitive then split(path, ' -> ')[0] end) as sensitive_source_nodes,
        array_unique_agg(split(table_path, ' -> ')[0]) as source_tables,
        boolor_agg(is_sensitive) as is_sensitive
    from network_cte
    where
        table_reference not like 'RAW.%'
        and table_reference not like 'TRANSFORMATION.DBT_%' -- Old Intermediate Model Convention
    group by all
)

select *
from final
