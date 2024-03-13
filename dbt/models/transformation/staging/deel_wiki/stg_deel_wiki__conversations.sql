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
        case
            when
                lower(c.user_type) = 'deel_user' and (c.profile_type is null or c.profile_type = 'client')
                or lower(c.user_type) = 'slack_external_user'
                then 'client'

            when
                lower(c.user_type) = 'deel_admin'
                or lower(c.user_type) = 'deel_slack'
                or lower(c.user_type) = 'zapier_user'
                or lower(c.user_type) = 'extension_user'
                then 'internal'

            when lower(c.user_type) = 'deel_user' and c.profile_type = 'employee' then 'employee'
            else 'unknown'
        end as user_category,

        case
            when contains(lower(c.user_type),'slack') then 'slack'
            when contains(lower(c.user_type),'zapier') then 'zapier'
            else 'app'
        end as channel,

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
