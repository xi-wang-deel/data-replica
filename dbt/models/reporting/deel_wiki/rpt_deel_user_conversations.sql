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

        -- Numerics
        cc.feedback_score,

        -- Booleans
        cc.is_reviewed

    from {{ ref('stg_deel_wiki__conversation_content') }} cc
        left join {{ ref('stg_deel_wiki__conversations') }} c
            on cc.conversation_id = c.conversation_id
    where c.user_type = 'DEEL_USER' -- filtering for only internal deel users
)

select *
from final
