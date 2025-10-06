-- stg_dbt_manifest_deel__nodes.sql

{{ config(
    materialized = 'view',
    schema = 'dbt_manifest_deel',
    tags = ['dbt_manifest']
) }}

with nodes as (
    select
        *,
        parse_json(replace(nullif(config, ''), 'None', 'Null')) as config_parsed,
        parse_json(replace(nullif(depends_on, ''), 'None', 'Null')) as depends_on_parsed,
        parse_json(replace(nullif(meta, ''), 'None', 'Null')) as meta_parsed,
        parse_json(replace(nullif(columns, ''), 'None', 'Null')) as columns_parsed
    from {{ source('dbt_manifest', 'nodes') }}
),

final as (
    select
        -- IDs
        n.unique_id as node_id,
        n.invocation_id,

        -- Strings
        n.original_file_path as node_file_path,
        n.name as node_name,
        n.config_parsed['alias']::varchar as node_alias,
        n.resource_type,
        n.config_parsed['materialized']::varchar as materialization_type,
        n."group" as group_name,
        nullif(n.description, '') as description,
        lower(n.database) as database,
        n.schema,
        n.compiled_sql,

        -- Booleans
        nullif(n.description, '') is not null as is_described,

        -- Timestamps
        to_timestamp(floor(n.created_at::float)::int) as created_at,

        -- Semi-structured data
        n.tags,
        n.sources,
        n.config_parsed as config,
        n.meta_parsed as meta,
        n.columns_parsed as columns,
        n.depends_on_parsed as depends_on
    from
        nodes as n
        inner join {{ ref('base_dbt_manifest_deel__metadata') }} as m
            on n.invocation_id = m.invocation_id
)

select * from final
