-- stg_dbt_manifest_deel__groups.sql

{{ config(
    materialized = 'view',
    schema = 'dbt_manifest_deel',
    tags = ['dbt_manifest']
) }}

with groups_object as (
    select
        *,
        parse_json(replace(nullif(owner, ''), 'None', 'Null')) as owner_parsed
    from {{ source('dbt_manifest', 'groups') }}
),

final as (
    select
        -- IDs
        g.group_id,
        g.invocation_id,

        -- Strings
        g.name as group_name,
        g.resource_type,
        g.path as groups_file_path,
        g.owner_parsed['slack_group_id']::varchar as slack_group_id,
        -- Numbers

        -- Booleans

        -- Timestamps

        -- Semi-structured data
        g.owner_parsed as owner
    from
        groups_object as g
        inner join {{ ref('base_dbt_manifest_deel__metadata') }} as m
            on g.invocation_id = m.invocation_id
)

select * from final
