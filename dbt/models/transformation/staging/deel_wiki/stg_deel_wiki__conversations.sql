-- stg_deel_wiki__conversations.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_wiki',
    tags = ['daily']
  )
}}

with final as (
    select

        -- IDs
        id as conversation_id,
        organization_id,
        profile_id,

        -- Strings
        user_type,
        title,
        profile_type,

        -- Numerics
        user_ref,
        user_email,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at

    from {{ source('wiki_deel', 'conversations') }}
    where not _fivetran_deleted
)

select *
from final
