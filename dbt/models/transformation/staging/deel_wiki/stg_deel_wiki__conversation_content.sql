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
        feedback_group,
        resolution,
        status,
        answer_type,
        gpt_type,
        ai_type,

        -- Numerics
        score as feedback_score,
        feedback_last_response_time,
        feedback_total_response_time,
        feedback_close_time,
        json_extract_path_text(costs, 'routing')::varchar as routing_cost,
        json_extract_path_text(costs, 'answer_generation')::varchar as answer_generation_cost,
        routing_cost + answer_generation_cost as cost_per_query,

        -- Booleans
        reviewed as is_reviewed,
        answered_question as is_answered,
        is_advanced,
        is_cached_question as is_cached,

        -- Dates

        -- Timestamps
        feedback_opened_at,
        created_at,
        slack_message_ts as slack_message_sent_at

    from {{ source('wiki_deel', 'conversation_content') }}
    where not _fivetran_deleted
)

select *
from final
