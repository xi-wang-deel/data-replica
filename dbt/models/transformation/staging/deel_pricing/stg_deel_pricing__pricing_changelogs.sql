-- stg_deel_pricing__pricing_changelogs.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_pricing',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as pricing_changelog_id,
        public_id,
        user_public_id,
        organization_public_id,

        -- Strings
        product,
        source,
        source_reference,


        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,

        -- Semi-structured data
        parse_json(old_pricing::varchar) as old_pricing,
        parse_json(new_pricing::varchar) as new_pricing

    from {{ source('deel_pricing_stream', 'pricing_changelogs') }}
    where
        "_meta/op" != 'd'
)

select *
from final
