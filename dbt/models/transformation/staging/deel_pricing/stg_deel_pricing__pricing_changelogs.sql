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
        created_at,
        updated_at,

        -- Semi-structured data
        old_pricing,
        new_pricing

    from {{ source('deel_pricing', 'pricing_changelogs') }}
    where
        _fivetran_deleted = false
)

select *
from final
