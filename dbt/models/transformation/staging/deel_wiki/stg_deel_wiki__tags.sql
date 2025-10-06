-- stg_deel_wiki__tags.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_wiki',
    unique_key = 'tag_id',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id as tag_id,
        category_id,

        -- Strings
        tag,
        title as tag_title,

        -- Numerics

        -- Booleans
        enabled_in_feedbacks as is_enabled_in_feedbacks,

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        flow_published_at::timestamp_tz as _fivetran_synced, -- To be removed: This key was kept for downstream backward compatibility
        flow_published_at::timestamp_tz as _record_synced_at


        -- Semi-structured data

    from {{ source('wikijs_public_stream', 'tags') }}
    where "_meta/op" != 'd'
)

select *
from final
