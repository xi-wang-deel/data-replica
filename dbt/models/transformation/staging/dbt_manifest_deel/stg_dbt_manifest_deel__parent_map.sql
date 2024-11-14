-- stg_dbt_manifest_deel__parent_map.sql

{{ config(
    materialized = 'view',
    schema = 'dbt_manifest_deel',
    tags = ['dbt_manifest']
) }}

with final as (
    select
        -- IDs
        pm.unique_record_id,
        pm.node_id,
        pm.parent_node_id,
        pm.invocation_id,

        -- Strings
        split_part(pm.node_id, '.', 1) as node_resource_type,
        split_part(pm.parent_node_id, '.', 1) as parent_node_resource_type,
        split_part(pm.parent_node_id, '.', 3) as parent_name_name

        -- Numbers

        -- Booleans

        -- Timestamps

        -- Semi-structured data

    from
        {{ source('dbt_manifest', 'parent_map') }} as pm
        inner join {{ ref('base_dbt_manifest_deel__metadata') }} as m
            on pm.invocation_id = m.invocation_id
)

select * from final
