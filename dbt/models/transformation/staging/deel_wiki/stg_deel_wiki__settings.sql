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
        flow_published_at::timestamp_tz as _fivetran_synced, -- To be removed: This key was kept for downstream backward compatibility
        flow_published_at::timestamp_tz as _record_synced_at,

        -- Semi-structured data
        value as settings_value

    from {{ source('wikijs_public_stream', 'settings') }}
    where "_meta/op" != 'd'
)

select *
from final
