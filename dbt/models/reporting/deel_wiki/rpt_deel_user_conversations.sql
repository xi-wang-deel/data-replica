-- rpt_deel_user_conversations.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_wiki',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        cc.conversation_content_id,
        cc.conversation_id,
        c.organization_id,
        c.user_ref as user_id,

        -- Strings
        cc.question,
        cc.answer,
        cc.status,
        cc.feedback,
        c.user_type,
        o.csm as csm_name,
        o.name as organization_name,
        p.name as user_name,
        p.email as user_email,

        -- Numerics
        cc.feedback_score,

        -- Booleans
        cc.is_reviewed,

        -- Timestamps
        cc.created_at

    from {{ ref('stg_deel_wiki__conversation_content') }} cc
        left join {{ ref('stg_deel_wiki__conversations') }} c
            on cc.conversation_id = c.conversation_id
        left join {{ ref('dim_profile') }} p
             on c.user_ref = p.user_id and c.organization_id = p.last_organization_id
        left join {{ ref('dim_organization') }} o
            on o.organization_id = c.organization_id
    where c.user_type = 'DEEL_USER' -- filtering for only internal deel users
        and c.organization_id is not null
        and o.name != 'Deel Internal' -- we don't want to expose this
        and p.profile_type = 'client'
)

select *
from final
