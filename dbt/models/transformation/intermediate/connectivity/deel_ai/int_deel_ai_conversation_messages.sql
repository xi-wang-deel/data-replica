-- int_deel_ai_conversation_messages.sql

{{
  config(
    materialized = 'table',
    schema = 'connectivity',
    tags = ['hourly']
  )
}}

{% set answer_types_to_difm_workflows = {
    'change_email': 'change email',
    'action_timeoff': 'request time off'
} %}


with conversations as (

    select
        conversation_id,
        organization_id,
        user_id,
        profile_id,
        sunshine_conversation_id,
        user_type,
        profile_type,
        user_category,
        user_email,
        channel,
        worker_type,
        created_at
    from {{ ref('stg_deel_wiki__conversations') }}

),

conversation_message_tags as (

    select
        conversation_content_id,
        items_in_interest,
        is_product_interest,
        business_lines,
        country_codes,
        is_tagged as is_message_tagged
    from {{ ref('stg_deel_wiki__conversation_tags') }}

),

conversation_chat_support_tags as (

    select
        conversation_id,
        reason_for_chat,
        business_lines,
        country_codes,
        items_in_interest,
        is_product_interest,
        has_asked_for_documents,
        has_asked_for_knowledge,
        has_flagged_problem,
        has_wanted_perform_action,
        is_chat_support_tagged
    from {{ ref('int_deel_ai_chat_support_conversation_tags') }}

),

conversation_internal_tags as (

    select
        conversation_id,
        is_personal_question,
        is_sop_related,
        sop_required,
        is_internal_tagged
    from {{ ref('stg_deel_wiki__conversation_internal_tags') }}

),

conversation_messages as (

    select *
    from {{ ref('stg_deel_wiki__conversation_content') }}

),

conversation_sat_scores as (

    select
        deel_ai_conversation_id as conversation_id,
        customer_sentiment_reasoning,
        agent_communication_reasoning,
        resolution_reasoning,
        customer_sentiment_score,
        agent_communication_score,
        resolution_score,
        final_sat_score,
        sat_score_created_at
    from {{ ref('stg_data_science_deel__ai_sat_score_deel_ai') }}

),

conversation_root_causes as (

    select
        deel_ai_conversation_id as conversation_id,
        root_cause as zd_root_cause,
        zd_root_cause_domain_title,
        zd_root_cause_issue
    from {{ ref('stg_data_science_deel__deel_ai_root_cause') }}

),

root_cause_categories as (

    select
        conversation_id,
        ai_root_cause_category,
        ai_root_cause_subcategory,
        ai_root_cause_summary,
        ai_root_cause_top_issues,
        ai_root_cause_category_probability,
        ai_root_cause_subcategory_probability
    from {{ ref('stg_data_science_deel__deel_ai_tagging_contextual_root_cause_ai') }}

),

conversation_summaries as (

    select
        conversation_id,
        issue_summary
    from {{ ref('stg_data_science_deel__deel_ai_conversation_summary') }}

),

final as (

    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['messages.conversation_content_id', 'conversations.conversation_id']) }} as conversation_pk_id,
        messages.conversation_content_id,
        conversations.conversation_id,
        conversations.organization_id,
        conversations.user_id,
        conversations.profile_id,
        conversations.sunshine_conversation_id,

        -- Strings
        messages.question,
        messages.answer,
        messages.message_type,
        messages.answer_type,
        max(case
            {%- for answer_type, difm_workflow in answer_types_to_difm_workflows.items() %}
                when conversations.user_type = 'DEEL_EVERYWHERE' and messages.answer_type = '{{ answer_type }}' then '{{ difm_workflow }}'
            {% endfor -%}
        end) over (partition by conversations.conversation_id) as difm_workflow,

        messages.feedback_status,
        messages.feedback,
        messages.feedback_group,
        messages.gpt_type,
        messages.ai_type,
        messages.tool_name,
        messages.escalation_score_status,
        conversations.user_type,
        conversations.profile_type,
        conversations.user_category,
        conversations.user_email,
        conversations.channel,
        conversations.worker_type,
        chat_support_tags.reason_for_chat,
        iff(conversations.user_type = 'DEEL_EVERYWHERE', chat_support_tags.business_lines, message_tags.business_lines) as business_lines,
        iff(conversations.user_type = 'DEEL_EVERYWHERE', chat_support_tags.items_in_interest, message_tags.items_in_interest) as items_in_interest,
        iff(conversations.user_type = 'DEEL_EVERYWHERE', chat_support_tags.country_codes, message_tags.country_codes) as country_codes,
        internal_tags.sop_required,
        root_causes.zd_root_cause,
        root_causes.zd_root_cause_domain_title,
        root_causes.zd_root_cause_issue,
        root_cause_categories.ai_root_cause_category,
        root_cause_categories.ai_root_cause_subcategory,
        root_cause_categories.ai_root_cause_summary,
        root_cause_categories.ai_root_cause_top_issues,
        sat_scores.customer_sentiment_reasoning,
        sat_scores.agent_communication_reasoning,
        sat_scores.resolution_reasoning,
        conversation_summaries.issue_summary,

        -- Numerics
        messages.feedback_score,
        messages.feedback_last_response_time,
        messages.feedback_total_response_time,
        messages.feedback_close_time,
        messages.routing_cost,
        messages.answer_generation_cost,
        messages.cost_per_query,
        messages.escalation_score,
        root_cause_categories.ai_root_cause_category_probability,
        root_cause_categories.ai_root_cause_subcategory_probability,
        row_number()
            over (partition by conversations.conversation_id, messages.message_type order by messages.created_at)
            as conversation_content_rank,
        row_number()
            over (partition by conversations.conversation_id, messages.message_type order by messages.created_at desc)
            as conversation_content_rank_desc,

        -- SAT Scores
        sat_scores.customer_sentiment_score,
        sat_scores.agent_communication_score,
        sat_scores.resolution_score,
        sat_scores.final_sat_score,

        -- Booleans
        messages.is_negative_feedback,
        messages.is_feedback_reviewed,
        messages.is_question_answered,
        messages.is_gpt_type_advanced,
        messages.is_answer_cached,
        messages.is_agent,
        max(messages.has_attachment) over (partition by conversations.conversation_id) as has_attachment,
        max(messages.is_long_process_request) over (partition by conversations.conversation_id) as is_long_process_request,
        max(coalesce(messages.ai_type = 'pre_canned', false))
            over (partition by conversations.conversation_id)
            as is_pre_canned,
        max(coalesce(messages.answer_type = 'sammy_ai_walkthrough', false))
            over (partition by conversations.conversation_id)
            as is_sammy_ai_walkthrough,

        -- If any message is TRUE, returns TRUE; otherwise FALSE
        max(messages.is_urgent_escalation) over (partition by conversations.conversation_id) as is_urgent_escalation,
        max(messages.is_repetitive_escalation) over (partition by conversations.conversation_id) as is_repetitive_escalation,

        iff(conversations.user_type = 'DEEL_EVERYWHERE', chat_support_tags.is_product_interest, message_tags.is_product_interest)
            as is_product_interest,
        message_tags.is_message_tagged,
        chat_support_tags.has_asked_for_documents,
        chat_support_tags.has_asked_for_knowledge,
        chat_support_tags.has_flagged_problem,
        chat_support_tags.has_wanted_perform_action,
        chat_support_tags.is_chat_support_tagged,
        internal_tags.is_personal_question,
        internal_tags.is_sop_related,
        internal_tags.is_internal_tagged,
        conversation_content_rank = 1 as is_first_question_in_conversation,
        conversation_content_rank_desc = 1 as is_last_question_in_conversation,

        -- Timestamps
        messages.created_at as message_created_at,
        conversations.created_at as conversation_initiated_at,
        messages.feedback_opened_at,
        messages.feedback_review_started_at,
        messages.feedback_review_resolved_at,
        messages.feedback_review_closed_at,
        messages.slack_message_sent_at,
        sat_scores.sat_score_created_at,

        -- Semi-structured data
        messages.deel_kb_pages

    from conversations
        inner join conversation_messages as messages
            on conversations.conversation_id = messages.conversation_id
        left join conversation_message_tags as message_tags
            on messages.conversation_content_id = message_tags.conversation_content_id
        left join conversation_chat_support_tags as chat_support_tags
            on conversations.conversation_id = chat_support_tags.conversation_id
        left join conversation_internal_tags as internal_tags
            on conversations.conversation_id = internal_tags.conversation_id
        left join conversation_sat_scores as sat_scores
            on conversations.conversation_id = sat_scores.conversation_id
        left join conversation_root_causes as root_causes
            on conversations.conversation_id = root_causes.conversation_id
        left join root_cause_categories
            on conversations.conversation_id = root_cause_categories.conversation_id
        left join conversation_summaries
            on conversations.conversation_id = conversation_summaries.conversation_id

)

select
    *,
    difm_workflow is not null as is_difm
from final
