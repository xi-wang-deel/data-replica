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
        c.conversation_content_id,
        c.conversation_id,
        c.user_id,

        -- Strings
        c.question,
        c.answer,
        c.feedback_status as status,
        c.feedback,
        c.gpt_type,
        c.user_type,
        o.csm as csm_name,
        o.name as organization_name,
        p.name as user_name,
        p.email as user_email,

        -- Numerics
        c.feedback_score,

        -- Booleans
        c.is_feedback_reviewed as is_reviewed,
        c.is_question_answered as is_answered,

        -- Timestamps
        c.created_at

    from {{ ref('dim_organization') }} as o
        --joining to dim_organization will remove null organization id entries from fact_conversations, thus removing deel internal rows
        left join {{ ref('fact_deel_ai_conversations') }} as c
            on o.organization_id = c.organization_id
        left join {{ ref('dim_profile') }} as p
            on c.user_id = p.user_id and c.organization_id = p.last_organization_id
    where
        o.organization_id is not null
        and o.name != 'Deel Internal' -- we don't want to expose this
        and o.has_insights_enabled = true
)

select *
from final
