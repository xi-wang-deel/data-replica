-- stg_deel_wiki__settings.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_wiki',
    unique_key = 'settings_key',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        key as settings_key,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        updatedat::timestamp_tz as settings_updated_at,
        _fivetran_synced,

        -- Semi-structured data
        value as settings_value

    from {{ source('wiki_public', 'settings') }}
    where _fivetran_deleted = false
)

select *
from final
