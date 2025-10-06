-- stg_dbt_manifest_deel__sources.sql

{{ config(
    materialized = 'view',
    schema = 'dbt_manifest_deel',
    tags = ['dbt_manifest']
) }}

with sources as (
    select
        *,
        parse_json(replace(nullif(freshness, ''), 'None', 'Null')) as freshness_parsed
    from {{ source('dbt_manifest', 'sources') }}
),

final as (
    select
        -- IDs
        s.unique_id as source_id,
        s.invocation_id,

        -- Strings
        s.source_name,
        nullif(s.source_description, '') as source_description,
        lower(s.database) as database,
        s.schema,

        -- Numbers

        -- Booleans

        -- Timestamps
        to_timestamp(floor(s.created_at::float)::int) as created_at,

        -- Semi-structured data
        s.freshness_parsed as freshness
    from
        sources as s
        inner join {{ ref('base_dbt_manifest_deel__metadata') }} as m
            on s.invocation_id = m.invocation_id
)

select * from final
