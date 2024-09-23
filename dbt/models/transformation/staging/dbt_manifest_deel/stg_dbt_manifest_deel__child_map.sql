-- stg_dbt_manifest_deel__child_map.sql

{{ config(
    materialized = 'view',
    schema = 'dbt_manifest_deel',
    tags = ['dbt_manifest']
) }}

with final as (
    select
        -- IDs
        cm.unique_record_id,
        cm.node_id,
        cm.child_node_id,
        cm.invocation_id

        -- Strings

        -- Numbers

        -- Booleans

        -- Timestamps

        -- Semi-structured data

    from
        {{ source('dbt_manifest', 'child_map') }} as cm
        inner join {{ ref('base_dbt_manifest_deel__metadata') }} as m
            on cm.invocation_id = m.invocation_id
)

select * from final
