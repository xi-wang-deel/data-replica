-- stg_deel_wiki__conversation_content.sql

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
        id as conversation_content_id,
        conversation_id,

        -- Strings
        feedback,
        question,
        answer,
        feedback_type,
        resolution,
        status,
        answer_type,
        gpt_type,

        -- Numerics
        score as feedback_score,
        feedback_last_response_time,
        feedback_total_response_time,
        feedback_close_time,
        token_usage,

        -- Booleans
        reviewed as is_reviewed,
        answered_question as is_answered_question,

        -- Dates

        -- Timestamps
        feedback_opened_at,
        created_at

    from {{ source('wiki_deel', 'conversation_content') }}
    where not _fivetran_deleted
)

select *
from final
