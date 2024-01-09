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
        c.organization_id,
        cc.conversation_content_id,
        cc.conversation_id,
        c.user_ref as user_id,

        -- Strings
        cc.question,
        cc.answer,
        cc.status,
        cc.feedback,
        cc.gpt_type,
        c.user_type,
        o.csm as csm_name,
        o.name as organization_name,
        p.name as user_name,
        p.email as user_email,

        -- Numerics
        cc.feedback_score,
        cc.token_usage,
        cc.cost_per_1k_token,
        cc.cost_per_query,

        -- Booleans
        cc.is_reviewed,
        cc.is_answered_question,

        -- Timestamps
        cc.created_at

    from {{ ref('dim_organization') }} as o
        left join {{ ref('stg_deel_wiki__conversations') }} as c
            on o.organization_id = c.organization_id
        left join {{ ref('stg_deel_wiki__conversation_content') }} as cc
            on c.conversation_id = cc.conversation_id
        left join {{ ref('dim_profile') }} as p
            on c.user_ref = p.user_id and c.organization_id = p.last_organization_id
    where
        o.organization_id is not null
        and o.name != 'Deel Internal' -- we don't want to expose this
        and o.has_insights_enabled = true
)

select *
from final
