-- stg_deel_wiki__conversation_content.sql

{{
  config(
    materialized = 'table',
    schema = 'deel_wiki',
    tags = ['hourly']
  )
}}

with normalized as (  -- Normalize metadata & pages to JSON

    select
        *,
        -- metadata → OBJECT or NULL (handles double-encoded)
        case
            when typeof(metadata) = 'OBJECT' then metadata
            when typeof(metadata) = 'VARCHAR' then try_parse_json(try_parse_json(metadata::varchar))
        end as metadata_normalized,
        -- pages → ARRAY (preferred) or NULL (handles ARRAY/OBJECT/VARCHAR/double-encoded)
        case
            when typeof(pages) = 'ARRAY' then pages
            when typeof(pages) = 'OBJECT' then array_construct(pages)
            when typeof(pages) = 'NULL_VALUE' then null
            when typeof(pages) = 'VARCHAR'
                then
                    case
                        when typeof(try_parse_json(pages::varchar)) = 'ARRAY'
                            then try_parse_json(pages::varchar)
                        when typeof(try_parse_json(pages::varchar)) = 'OBJECT'
                            then array_construct(try_parse_json(pages::varchar))
                        when typeof(try_parse_json(try_parse_json(pages::varchar))) = 'ARRAY'
                            then try_parse_json(try_parse_json(pages::varchar))
                        when typeof(try_parse_json(try_parse_json(pages::varchar))) = 'OBJECT'
                            then array_construct(try_parse_json(try_parse_json(pages::varchar)))
                        when regexp_like(pages::string, '^[\\s]*$') then null
                    end
        end as pages_normalized
    from {{ source('wikijs_deel_stream', 'conversation_content') }}
    where "_meta/op" != 'd'

),

final as (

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
        {{ nullify('gpt_type') }} as gpt_type,
        {{ nullify('ai_type') }} as ai_type,
        tool_name,
        agent_email,
        agent_name,
        case
            -- convo flagged as bypassed → force all rows to 'agent'
            when
                max(case when (coalesce(metadata_normalized['bypassAi']::boolean, false)) then 1 else 0 end)
                    over (partition by conversation_id)
                > 0
                then 'agent'

            -- fallback override: no ai answers + no ai_type + agent present → 'agent'
            when
                coalesce(
                    max(case when answer_nullified is not null then 1 else 0 end)
                        over (partition by conversation_id), 0
                ) = 0
                and coalesce(
                    max(case when ai_type is not null then 1 else 0 end)
                        over (partition by conversation_id), 0
                ) = 0
                and coalesce(
                    max(case when (agent_email is not null or agent_name is not null) then 1 else 0 end)
                        over (partition by conversation_id), 0
                ) > 0
                then 'agent'

            -- per-row: ai if answer exists
            when answer_nullified is not null then 'ai'

            -- per-row: once any agent seen in convo timeline → rest 'agent'
            when
                sum(case
                    when
                        is_agent = true
                        or (answer_nullified is null and (agent_email is not null or agent_name is not null))
                        then 1
                    else 0
                end) over (
                    partition by conversation_id
                    order by created_at, conversation_content_id
                    rows between unbounded preceding and current row
                ) > 0
                then 'agent'

            -- otherwise → 'ai'
            else 'ai'
        end as message_type,

        case
            when metadata_normalized['escalation_score'] is null then null
            when metadata_normalized['escalation_score']::float > 0.2 then 'forced_escalation'
            when metadata_normalized['escalation_score']::float between 0.0 and 0.2 then 'potential_escalation'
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
        metadata_normalized['escalation_score']::float as escalation_score,

        -- Booleans
        reviewed as is_feedback_reviewed,
        answered_question as is_question_answered,
        is_advanced as is_gpt_type_advanced,
        is_cached_question as is_answer_cached,
        is_agent,
        lower(feedback_group) in ('inaccurate', 'incorrect', 'irrelevant', 'no_answer', 'not_enough_details', 'other', 'thumbs_down', 'wrong_topic')
            as is_negative_feedback,
        coalesce(metadata_normalized['is_urgent_escalation']::boolean, false) as is_urgent_escalation,
        coalesce(metadata_normalized['is_repetitive_escalation']::boolean, false) as is_repetitive_escalation,
        coalesce(answer_type_lowered in ('request_immigration', 'request_process'), false) as is_long_process_request,
        coalesce(metadata_normalized['bypassAi']::boolean, false) as is_ai_bypassed,
        coalesce(array_size(metadata_normalized:"attachments") > 0, false) as has_attachment,

        -- Dates

        -- Timestamps
        feedback_opened_at,
        timestampadd(millisecond, feedback_last_response_time, feedback_opened_at) as feedback_review_started_at,
        timestampadd(millisecond, feedback_total_response_time, feedback_opened_at) as feedback_review_resolved_at,
        timestampadd(millisecond, feedback_close_time, feedback_opened_at) as feedback_review_closed_at,
        created_at::timestamp as created_at,
        slack_message_ts::timestamp as slack_message_sent_at,

        -- Semi-structured data
        pages_normalized as deel_kb_pages,
        metadata_normalized as metadata

    from normalized

)

select * rename (answer_nullified as answer, answer_type_lowered as answer_type)
from final
