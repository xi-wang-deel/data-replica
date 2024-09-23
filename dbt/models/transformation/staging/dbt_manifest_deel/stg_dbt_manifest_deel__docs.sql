-- stg_dbt_manifest_deel__docs.sql

{{ config(
    materialized = 'view',
    schema = 'dbt_manifest_deel',
    tags = ['dbt_manifest']
) }}

with final as (
    select
        -- IDs
        d.unique_id as docs_id,
        d.invocation_id,

        -- Strings
        d.name as docs_name,
        d.resource_type,
        d.original_file_path as docs_file_path,
        d.block_contents as docs_block_content

        -- Numbers

        -- Booleans

        -- Timestamps

        -- Semi-structured data

    from
        {{ source('dbt_manifest', 'docs') }} as d
        inner join {{ ref('base_dbt_manifest_deel__metadata') }} as m
            on d.invocation_id = m.invocation_id
)

select * from final
