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
        null as routing_cost, --placeholder for column to be ingested
        null as answer_generation_cost, --placeholder for column to be ingested
        routing_cost + answer_generation_cost as cost_per_query,

        -- Booleans
        reviewed as is_reviewed,
        answered_question as is_answered,

        -- Dates

        -- Timestamps
        feedback_opened_at,
        created_at

    from {{ source('wiki_deel', 'conversation_content') }}
    where not _fivetran_deleted
)

select *
from final
