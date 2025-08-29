-- outbound_customer_conversation_interactions.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'customer_conversations',
    tags = ['daily'],
  )
}}

with final as (

    select
        interaction_key,
        conversation_key,
        channel,
        subject,
        organization_id,
        organization_name,
        participants,
        participants_array,
        sender_email,
        sender_profile_id,
        start_at,
        end_at,
        interaction,
        url,
        ai_conversation_summary,
        ai_root_cause_category,
        ai_root_cause_subcategory,
        ai_root_cause_summary,
        ai_root_cause_top_issues,
        ai_confidence_score,
        gong_call_spotlight_brief,
        gong_call_spotlight_key_points,
        gong_call_spotlight_next_steps,
        zendesk_type,
        zendesk_user_role,
        zendesk_brand_name,
        zendesk_via_channel,
        zendesk_csat_answer1,
        zendesk_csat_answer2,
        zendesk_csat_additional_feedback,
        salesforce_activity_owner_role,
        deel_ai_customer_sentiment_reasoning,
        deel_ai_agent_communication_reasoning,
        deel_ai_resolution_reasoning,
        gainsight_type_name,
        gainsight_source,
        sentiment_score_frustration,
        sentiment_score_gratitude,
        sentiment_score_urgency,
        sentiment_score_confusion,
        sentiment_score_satisfaction
    from {{ ref('fact_customer_conversation_interactions') }}

)

select *
from final
