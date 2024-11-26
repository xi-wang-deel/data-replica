-- fact_wiki_conversation_pages.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_wiki',
    unique_key = 'conversation_content_pages_id',
    tags = ['daily']
  )
}}

with int_deel_ai_conversations as (
    select *
    from {{ ref('int_deel_ai_conversation_messages') }}
),

flattened_conversations_page as (
    select
        dai.*,
        page_details.value['id']::int as page_id,
        row_number() over (
            partition by dai.conversation_content_id
            order by page_id
        ) as conversation_content_page_rank

    from int_deel_ai_conversations as dai,
        lateral flatten(input => dai.deel_kb_pages) as page_details

    qualify row_number() over (partition by page_id, dai.conversation_content_id order by dai.message_created_at) = 1 --removes duplicates when deel_kb_pages repeats the same page_id multiple times
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['page_id', 'conversation_content_id']) }} as conversation_content_pages_id,
        conversation_content_id,
        conversation_id,
        page_id,
        user_id,

        -- Strings
        user_type,
        user_category,
        question,
        answer,
        feedback_group,
        answer_type,
        reason_for_chat,
        items_in_interest,

        -- Numerics
        feedback_score,

        -- Booleans
        is_question_answered,
        is_first_question_in_conversation,
        is_last_question_in_conversation,
        conversation_content_page_rank,

        -- Timestamps
        message_created_at

    from flattened_conversations_page

)

select *
from final
