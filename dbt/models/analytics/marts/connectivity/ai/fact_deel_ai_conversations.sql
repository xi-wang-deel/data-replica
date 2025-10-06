-- fact_deel_ai_conversations.sql

{{
  config(
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'table',
    schema = 'deel_ai',
    tags = ['hourly']
  )
}}

with conversation_messages as (

    select *
    from {{ ref('int_deel_ai_conversation_messages') }}
    where message_type = 'ai'

),

chat_support_statuses as (

    select
        conversation_pk_id,
        ticket_ids,
        sunshine_conversation_id,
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
        messages.conversation_pk_id,
        messages.conversation_id,
        messages.conversation_content_id,
        messages.organization_id,
        messages.user_id,
        messages.profile_id,
        cs.sunshine_conversation_id,
        cs.ticket_ids,

        messages.user_type,
        messages.profile_type,
        messages.user_category,
        messages.channel,
        messages.worker_type,
        messages.question,
        messages.answer,
        messages.answer_type,
        messages.issue_summary,
        messages.difm_workflow,
        cs.chat_support_conversation_status,
        messages.escalation_score_status,
        messages.feedback_status,
        messages.feedback,
        messages.feedback_group,
        messages.gpt_type,
        messages.ai_type,
        messages.tool_name,
        messages.items_in_interest,
        messages.business_lines,
        messages.country_codes,
        messages.reason_for_chat,
        messages.sop_required,

        -- Zendesk root cause
        messages.zd_root_cause,
        messages.zd_root_cause_domain_title,
        messages.zd_root_cause_issue,

        -- AI root cause
        messages.ai_root_cause_category,
        messages.ai_root_cause_subcategory,
        messages.ai_root_cause_summary,
        messages.ai_root_cause_top_issues,
        messages.ai_root_cause_category_probability,
        messages.ai_root_cause_subcategory_probability,

        -- SAT score reasoning
        messages.customer_sentiment_reasoning,
        messages.agent_communication_reasoning,
        messages.resolution_reasoning,

        messages.feedback_score,
        messages.routing_cost,
        messages.answer_generation_cost,
        messages.cost_per_query,
        messages.escalation_score,
        cs.count_of_zendesk_tickets,
        messages.feedback_last_response_time,
        messages.feedback_total_response_time,
        messages.feedback_close_time,
        messages.conversation_content_rank,
        messages.conversation_content_rank_desc,

        -- SAT Scores
        messages.customer_sentiment_score,
        messages.agent_communication_score,
        messages.resolution_score,
        messages.final_sat_score,

        messages.is_first_question_in_conversation,
        messages.is_last_question_in_conversation,
        cs.is_escalated_without_ticket,
        cs.is_escalated_immediately,
        cs.is_support_suggested_by_ai,
        cs.is_support_suggestion_accepted,
        messages.is_urgent_escalation,
        messages.is_repetitive_escalation,
        messages.is_negative_feedback,
        cs.is_user_requested_agent_directly,
        messages.is_feedback_reviewed,
        messages.is_question_answered,
        messages.is_gpt_type_advanced,
        messages.is_answer_cached,
        messages.has_attachment,
        messages.is_long_process_request,
        messages.is_difm,
        messages.is_pre_canned,
        messages.is_sammy_ai_walkthrough,
        messages.is_product_interest,
        messages.is_message_tagged,
        messages.has_asked_for_documents,
        messages.has_asked_for_knowledge,
        messages.has_flagged_problem,
        messages.has_wanted_perform_action,
        messages.is_chat_support_tagged,
        messages.is_personal_question,
        messages.is_sop_related,
        messages.is_internal_tagged,

        messages.message_created_at as created_at,
        messages.conversation_initiated_at,
        messages.feedback_opened_at,
        messages.feedback_review_started_at,
        messages.feedback_review_resolved_at,
        messages.feedback_review_closed_at,
        messages.slack_message_sent_at,
        messages.sat_score_created_at

    from conversation_messages as messages
        left join chat_support_statuses as cs
            on messages.conversation_pk_id = cs.conversation_pk_id

)

select *
from final
