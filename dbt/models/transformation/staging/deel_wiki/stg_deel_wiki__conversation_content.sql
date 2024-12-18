-- stg_deel_wiki__conversation_content.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_wiki',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        -- IDs
        id::varchar as conversation_content_id,
        conversation_id::varchar as conversation_id,

        -- Strings
        {{ nullify('question') }} as question,
        {{ nullify('answer') }} as answer,
        trim(feedback) as feedback,
        lower(feedback_group) as feedback_group,
        lower(status) as feedback_status,

        lower(answer_type) as answer_type,
        {{ nullify('gpt_type') }} as gpt_type,
        {{ nullify('ai_type') }} as ai_type,

        case
            when metadata['escalation_score'] is null then null
            when metadata['escalation_score']::float > 0.2 then 'forced_escalation'
            when metadata['escalation_score']::float between 0.0 and 0.2 then 'potential_escalation'
            else 'low_chance_of_escalation'
        end as escalation_score_status,

        -- Numerics
        score as feedback_score,
        feedback_last_response_time,
        feedback_total_response_time,
        feedback_close_time,
        costs:routing::float as routing_cost,
        costs:answer_generation::float as answer_generation_cost,
        routing_cost + answer_generation_cost as cost_per_query,
        metadata['escalation_score']::float as escalation_score,

        -- Booleans
        reviewed as is_feedback_reviewed,
        answered_question as is_question_answered,
        is_advanced as is_gpt_type_advanced,
        is_cached_question as is_answer_cached,

        -- Dates

        -- Timestamps
        feedback_opened_at,
        timestampadd(millisecond, feedback_last_response_time, feedback_opened_at) as feedback_review_started_at,
        timestampadd(millisecond, feedback_total_response_time, feedback_opened_at) as feedback_review_resolved_at,
        timestampadd(millisecond, feedback_close_time, feedback_opened_at) as feedback_review_closed_at,
        created_at::timestamp as created_at,
        slack_message_ts::timestamp as slack_message_sent_at,

        -- Semi-structured data
        pages as deel_kb_pages,
        metadata

    from {{ source('wiki_deel', 'conversation_content') }}
    where _fivetran_deleted = false

)

select *
from final
