-- stg_dbt_manifest_deel__disabled.sql

{{ config(
    materialized = 'view',
    schema = 'dbt_manifest_deel',
    tags = ['dbt_manifest']
) }}

with disabled as (
    select
        *,
        parse_json(replace(nullif(config, ''), 'None', 'Null')) as config_parsed,
        parse_json(replace(nullif(meta, ''), 'None', 'Null')) as meta_parsed
    from {{ source('dbt_manifest', 'disabled') }}
),

final as (
    select
        -- IDs
        d.unique_id as node_id,
        d.invocation_id,

        -- Strings
        d."group" as group_name,
        d.original_file_path as node_file_path,
        d.name as node_name,
        d.resource_type,

        -- Numbers

        -- Booleans
        d.enabled as is_enabled,

        -- Timestamps
        to_timestamp(floor(d.created_at::float)::int) as created_at,

        -- Semi-structured data
        d.tags,
        d.config_parsed as config,
        d.meta_parsed as meta
    from
        disabled as d
        inner join {{ ref('base_dbt_manifest_deel__metadata') }} as m
            on d.invocation_id = m.invocation_id
)

select * from final
