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

        --GPT 4
        case
            when gpt_type = 'gpt-4-1106-preview' then 0.01
            when gpt_type = 'gpt-4-1106-vision-preview' then 0.01
            when gpt_type = 'gpt-4' then 0.03
            when gpt_type = 'gpt-4-0613' then 0.03
            when gpt_type = 'gpt-4-32k' then 0.06
            when left(gpt_type, 5) = 'gpt-4' then 0.03

            --GPT 3

            when gpt_type = 'gpt-3.5-turbo-1106' then 0.0010
            when gpt_type = 'gpt-3.5-turbo-instruct' then 0.0015
            when left(gpt_type, 7) = 'gpt-3.5' then 0.0010

        end
            as cost_per_1k_token,

        --GPT 4
        case
            when gpt_type = 'gpt-4-1106-preview' then 0.01
            when gpt_type = 'gpt-4-1106-vision-preview' then 0.01
            when gpt_type = 'gpt-4' then 0.03
            when gpt_type = 'gpt-4-0613' then 0.03
            when gpt_type = 'gpt-4-32k' then 0.06
            when left(gpt_type, 5) = 'gpt-4' then 0.03

            --GPT 3
            when gpt_type = 'gpt-3.5-turbo-1106' then 0.0010
            when gpt_type = 'gpt-3.5-turbo-instruct' then 0.0015
            when left(gpt_type, 7) = 'gpt-3.5' then 0.0010

        end * div0(token_usage, 1000)
            as cost_per_query,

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
