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
        _fivetran_synced


        -- Semi-structured data

    from {{ source('wiki_public', 'pageTags') }}
    where _fivetran_deleted = false
)

select *
from final
