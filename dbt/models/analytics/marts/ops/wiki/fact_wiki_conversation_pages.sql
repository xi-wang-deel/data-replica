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
    where message_type = 'ai'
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

chat_support_statuses as (

    select
        conversation_pk_id,
        ticket_ids,
        chat_support_conversation_status,
        count_of_zendesk_tickets,
        is_escalated_without_ticket,
        is_escalated_immediately,
        is_support_suggested_by_ai,
        is_support_suggestion_accepted,
        is_user_requested_agent_directly
    from {{ ref('int_deel_ai_chat_support_conversation_statuses') }}

),


final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['page_id', 'conversation_content_id']) }} as conversation_content_pages_id,
        conversation_content_id,
        f.conversation_id,
        page_id,
        user_id,
        c.ticket_ids,

        -- Strings
        user_type,
        user_category,
        question,
        answer,
        feedback_group,
        answer_type,
        reason_for_chat,
        items_in_interest,
        c.chat_support_conversation_status,
        customer_sentiment_reasoning,
        agent_communication_reasoning,
        resolution_reasoning,

        -- Numerics
        feedback_score,
        c.count_of_zendesk_tickets,
        customer_sentiment_score,
        agent_communication_score,
        resolution_score,
        final_sat_score,

        -- Booleans
        is_question_answered,
        is_first_question_in_conversation,
        is_last_question_in_conversation,
        conversation_content_page_rank,
        c.is_escalated_without_ticket,
        c.is_escalated_immediately,
        c.is_support_suggested_by_ai,
        c.is_support_suggestion_accepted,
        c.is_user_requested_agent_directly,

        -- Timestamps
        message_created_at

    from flattened_conversations_page f
        left join chat_support_statuses c
            on f.conversation_id = c.conversation_pk_id

)

select *
from final
