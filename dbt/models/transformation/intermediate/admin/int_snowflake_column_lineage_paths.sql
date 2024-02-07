-- int_snowflake_column_lineage_paths.sql

{{ config(
    materialized = 'table',
    schema = 'admin',
    tags = ['daily']
) }}

with edgelist as (

    select *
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
        cte.depth + 1 as depth,
        cte.is_sensitive
    from network_cte as cte
        inner join edgelist as e
            on cte.target = e.source
    where depth <= 10

),

-- If columns are created from 2 or more sources, consolidate all possible paths into a list
final as (
    select
        target as node,
        table_reference,
        column_name,
        array_unique_agg(path) as paths,
        array_unique_agg(split(path, ' -> ')[0]) as source_nodes,
        boolor_agg(is_sensitive) as is_sensitive
    from network_cte
    where table_reference not like 'RAW.%'
    group by all
)

select *
from final
