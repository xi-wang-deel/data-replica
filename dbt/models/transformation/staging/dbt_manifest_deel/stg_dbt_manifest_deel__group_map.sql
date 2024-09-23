-- stg_dbt_manifest_deel__group_map.sql

{{ config(
    materialized = 'view',
    schema = 'dbt_manifest_deel',
    tags = ['dbt_manifest']
) }}

with final as (
    select
        -- IDs
        gm.unique_record_id,
        gm.group_id,
        gm.node_id,
        gm.invocation_id

        -- Strings

        -- Numbers

        -- Booleans

        -- Timestamps

        -- Semi-structured data

    from
        {{ source('dbt_manifest', 'group_map') }} as gm
        inner join {{ ref('base_dbt_manifest_deel__metadata') }} as m
            on gm.invocation_id = m.invocation_id
)

select * from final
