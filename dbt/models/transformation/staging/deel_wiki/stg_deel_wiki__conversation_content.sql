-- stg_deel_wiki__conversation_content.sql

{{
  config(
    materialized = 'table',
    schema = 'deel_wiki',
    tags = ['hourly']
  )
}}

with final as (

    select
        -- IDs
        id::varchar as conversation_content_id,
        conversation_id::varchar as conversation_id,

        -- Strings
        {{ nullify('question') }} as question,
        {{ nullify('answer') }} as answer_nullified,
        trim(feedback) as feedback,
        lower(feedback_group) as feedback_group,
        lower(status) as feedback_status,

        lower(answer_type) as answer_type_lowered,
        max(case when answer_type_lowered = 'change_email' then 'change email' end) over (partition by conversation_id) as difm_workflow,
        {{ nullify('gpt_type') }} as gpt_type,
        {{ nullify('ai_type') }} as ai_type,
        agent_email,
        agent_name,
        case
        -- 'ai' if answer exists; 'agent' if flagged by agent interaction, null answer, or agent details
            when answer_nullified is not null then 'ai'
            when sum(case
                when
                    is_agent = true
                    or (answer_nullified is null and (agent_email is not null or agent_name is not null))
                    then 1
                else 0
            end) over (partition by conversation_id order by created_at) > 0 then 'agent'
            else 'ai'
        end as message_type,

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
        is_agent,
        lower(feedback_group) in ('inaccurate', 'incorrect', 'irrelevant', 'no_answer', 'not_enough_details', 'other', 'thumbs_down', 'wrong_topic')
            as is_negative_feedback,
        max(case when answer_type_lowered = 'change_email' then true else false end) over (partition by conversation_id) as is_difm, --noqa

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

select * rename (answer_nullified as answer, answer_type_lowered as answer_type)
from final
