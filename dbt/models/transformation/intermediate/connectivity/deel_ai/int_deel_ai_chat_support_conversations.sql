-- int_deel_ai_chat_support_conversations.sql

{{
  config(
    materialized = 'table',
    schema = 'connectivity',
    tags = ['hourly']
  )
}}

with chat_support_conversations_statuses as (
    select *
    from {{ ref('int_deel_ai_chat_support_conversation_statuses') }}
),

final as (

    select

        -- IDs
        conversation_id,
        sunshine_conversation_id,
        first_ticket_id,

        -- Strings
        chat_support_conversation_status,
        profile_type,
        worker_type,
        channel,
        reason_for_chat,

        -- Numerics
        coalesce(count_of_zendesk_tickets, 0) as count_zd_tickets,
        sum(feedback_score) as feedback_total_score,
        count(feedback_score) as feedbacks_submitted,
        count(case when is_negative_feedback then 1 end) as negative_feedbacks_submitted,

        -- Booleans
        is_escalated_without_ticket,
        is_escalated_immediately,
        is_support_suggested_by_ai,
        is_support_suggestion_accepted,

        -- Timestamps
        first_ticket_created_at,
        conversation_initiated_at,
        max(message_created_at) as last_message_at,

        ticket_ids

    from chat_support_conversations_statuses

    group by all
)

select *
from final
