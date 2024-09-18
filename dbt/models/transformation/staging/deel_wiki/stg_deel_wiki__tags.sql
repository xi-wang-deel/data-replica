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
        _fivetran_synced


        -- Semi-structured data

    from {{ source('wiki_public', 'tags') }}
    where _fivetran_deleted = false
)

select *
from final
