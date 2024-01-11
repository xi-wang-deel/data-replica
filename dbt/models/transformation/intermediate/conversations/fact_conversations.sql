-- fact_conversations.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_wiki',
    tags = ['daily']
  )
}}


    select

        -- IDs
        conversation_content_id,
        c.conversation_id,
        sha1(COALESCE(conversation_content_id,'0000')||'01010'||c.conversation_id) as conversation_pk_id,
        c.organization_id,
        c.user_ref as user_id,

        -- Strings
        cc.question,
        cc.answer,
        cc.status,
        cc.feedback,
        cc.gpt_type,
        c.user_type,


        -- Numerics
        cc.feedback_score,
        cc.feedback_last_response_time,
        cc.feedback_total_response_time,
        cc.feedback_close_time,
        cc.routing_cost,
        cc.answer_generation_cost,
        cc.cost_per_query,

        -- Booleans
        cc.is_reviewed,
        cc.is_answered,

        -- Dates

        -- Timestamps
        cc.feedback_opened_at,
        coalesce(cc.created_at, c.created_at) as created_at

    from {{ ref('stg_deel_wiki__conversations') }} as c
        left join {{ ref('stg_deel_wiki__conversation_content') }} as cc
            on c.conversation_id = cc.conversation_id


