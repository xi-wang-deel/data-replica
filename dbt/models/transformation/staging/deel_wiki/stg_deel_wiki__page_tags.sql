-- stg_deel_wiki__page_tags.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_wiki',
    unique_key = 'page_tag_id',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id as page_tag_id,
        pageid as page_id,
        tagid as tag_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        flow_published_at::timestamp_tz as _fivetran_synced, -- To be removed: This key was kept for downstream backward compatibility
        flow_published_at::timestamp_tz as _record_synced_at


        -- Semi-structured data

    from {{ source('wikijs_public_stream', 'pageTags') }}
    where "_meta/op" != 'd'
)

select *
from final
