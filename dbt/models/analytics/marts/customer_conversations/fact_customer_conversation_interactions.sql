-- fact_customer_conversation_interactions.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'customer_conversations',
    tags = ['daily'],
  )
}}

with

gong_interactions as (

    select
        interaction_key,
        conversation_key,
        channel,
        subject,
        organization_id,
        participants,
        participants_array,
        null as sender_email,
        null as sender_profile_id,
        start_at,
        end_at,
        interaction,
        url,
        null as ai_conversation_summary,
        null as ai_root_cause_category,
        null as ai_root_cause_subcategory,
        null as ai_root_cause_summary,
        null as ai_root_cause_top_issues,
        null as ai_confidence_score,
        call_spotlight_brief as gong_call_spotlight_brief,
        call_spotlight_key_points as gong_call_spotlight_key_points,
        call_spotlight_next_steps as gong_call_spotlight_next_steps,
        null as zendesk_type,
        null as zendesk_user_role,
        null as zendesk_brand_name,
        null as zendesk_via_channel,
        null as zendesk_csat_answer1,
        null as zendesk_csat_answer2,
        null as zendesk_csat_additional_feedback,
        null as salesforce_activity_owner_role,
        null as deel_ai_customer_sentiment_reasoning,
        null as deel_ai_agent_communication_reasoning,
        null as deel_ai_resolution_reasoning,
        null as gainsight_type_name,
        null as gainsight_source,
        null as aisat_score
    from {{ ref('int_gong_interactions') }}

),

zendesk_interactions as (

    select
        interaction_key,
        conversation_key,
        channel,
        subject,
        organization_id,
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
        null as gong_call_spotlight_brief,
        null as gong_call_spotlight_key_points,
        null as gong_call_spotlight_next_steps,
        type as zendesk_type,
        user_role as zendesk_user_role,
        brand_name as zendesk_brand_name,
        via_channel as zendesk_via_channel,
        csat_answer1 as zendesk_csat_answer1,
        csat_answer2 as zendesk_csat_answer2,
        csat_additional_feedback as zendesk_csat_additional_feedback,
        null as salesforce_activity_owner_role,
        null as deel_ai_customer_sentiment_reasoning,
        null as deel_ai_agent_communication_reasoning,
        null as deel_ai_resolution_reasoning,
        null as gainsight_type_name,
        null as gainsight_source,
        aisat_score
    from {{ ref('int_zendesk_interactions') }}

),

salesforce_interactions as (

    select
        interaction_key,
        conversation_key,
        channel,
        trim(regexp_replace(
            subject,
            '^(\\[Outreach\\] \\[Email\\] \\[Out\\] |\\[Outreach\\] \\[Email\\] \\[In\\] |Email: )',
            ''
        )) as subject,
        organization_id,
        participants,
        participants_array,
        sender_email,
        sender_profile_id,
        start_at,
        end_at,
        interaction,
        null as url,
        ai_issues_summary as ai_conversation_summary,
        ai_root_cause_category,
        ai_root_cause_subcategory,
        ai_root_cause_summary,
        ai_root_cause_top_issues,
        ai_confidence_score,
        null as gong_call_spotlight_brief,
        null as gong_call_spotlight_key_points,
        null as gong_call_spotlight_next_steps,
        null as zendesk_type,
        null as zendesk_user_role,
        null as zendesk_brand_name,
        null as zendesk_via_channel,
        null as zendesk_csat_answer1,
        null as zendesk_csat_answer2,
        null as zendesk_csat_additional_feedback,
        activity_owner_role as salesforce_activity_owner_role,
        null as deel_ai_customer_sentiment_reasoning,
        null as deel_ai_agent_communication_reasoning,
        null as deel_ai_resolution_reasoning,
        null as gainsight_type_name,
        null as gainsight_source,
        null as aisat_score
    from {{ ref('int_salesforce_email_interactions') }}

),

deel_ai_interactions as (

    select
        interaction_key,
        conversation_key,
        channel,
        subject,
        organization_id,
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
        null as gong_call_spotlight_brief,
        null as gong_call_spotlight_key_points,
        null as gong_call_spotlight_next_steps,
        null as zendesk_type,
        null as zendesk_user_role,
        null as zendesk_brand_name,
        null as zendesk_via_channel,
        null as zendesk_csat_answer1,
        null as zendesk_csat_answer2,
        null as zendesk_csat_additional_feedback,
        null as salesforce_activity_owner_role,
        customer_sentiment_reasoning as deel_ai_customer_sentiment_reasoning,
        agent_communication_reasoning as deel_ai_agent_communication_reasoning,
        resolution_reasoning as deel_ai_resolution_reasoning,
        null as gainsight_type_name,
        null as gainsight_source,
        aisat_score
    from {{ ref('int_deel_ai_interactions') }}

),

braze_interactions as (

    select
        interaction_key,
        conversation_key,
        channel,
        subject,
        organization_id,
        participants,
        null as participants_array,
        null as sender_email,
        null as sender_profile_id,
        start_at,
        end_at,
        interaction,
        null as url,
        null as ai_conversation_summary,
        null as ai_root_cause_category,
        null as ai_root_cause_subcategory,
        null as ai_root_cause_summary,
        null as ai_root_cause_top_issues,
        null as ai_confidence_score,
        null as gong_call_spotlight_brief,
        null as gong_call_spotlight_key_points,
        null as gong_call_spotlight_next_steps,
        null as zendesk_type,
        null as zendesk_user_role,
        null as zendesk_brand_name,
        null as zendesk_via_channel,
        null as zendesk_csat_answer1,
        null as zendesk_csat_answer2,
        null as zendesk_csat_additional_feedback,
        null as salesforce_activity_owner_role,
        null as deel_ai_customer_sentiment_reasoning,
        null as deel_ai_agent_communication_reasoning,
        null as deel_ai_resolution_reasoning,
        null as gainsight_type_name,
        null as gainsight_source,
        null as aisat_score
    from {{ ref('int_braze_interactions') }}

),

hubspot_interactions as (

    select
        interaction_key,
        conversation_key,
        channel,
        subject,
        organization_id,
        participants,
        null as participants_array,
        null as sender_email,
        null as sender_profile_id,
        start_at,
        end_at,
        interaction,
        null as url,
        null as ai_conversation_summary,
        null as ai_root_cause_category,
        null as ai_root_cause_subcategory,
        null as ai_root_cause_summary,
        null as ai_root_cause_top_issues,
        null as ai_confidence_score,
        null as gong_call_spotlight_brief,
        null as gong_call_spotlight_key_points,
        null as gong_call_spotlight_next_steps,
        null as zendesk_type,
        null as zendesk_user_role,
        null as zendesk_brand_name,
        null as zendesk_via_channel,
        null as zendesk_csat_answer1,
        null as zendesk_csat_answer2,
        null as zendesk_csat_additional_feedback,
        null as salesforce_activity_owner_role,
        null as deel_ai_customer_sentiment_reasoning,
        null as deel_ai_agent_communication_reasoning,
        null as deel_ai_resolution_reasoning,
        null as gainsight_type_name,
        null as gainsight_source,
        null as aisat_score
    from {{ ref('int_hubspot_interactions') }}

),

aws_interactions as (

    select
        interaction_key,
        conversation_key,
        channel,
        subject,
        organization_id,
        participants,
        null as participants_array,
        null as sender_email,
        null as sender_profile_id,
        start_at,
        end_at,
        interaction,
        null as url,
        null as ai_conversation_summary,
        null as ai_root_cause_category,
        null as ai_root_cause_subcategory,
        null as ai_root_cause_summary,
        null as ai_root_cause_top_issues,
        null as ai_confidence_score,
        null as gong_call_spotlight_brief,
        null as gong_call_spotlight_key_points,
        null as gong_call_spotlight_next_steps,
        null as zendesk_type,
        null as zendesk_user_role,
        null as zendesk_brand_name,
        null as zendesk_via_channel,
        null as zendesk_csat_answer1,
        null as zendesk_csat_answer2,
        null as zendesk_csat_additional_feedback,
        null as salesforce_activity_owner_role,
        null as deel_ai_customer_sentiment_reasoning,
        null as deel_ai_agent_communication_reasoning,
        null as deel_ai_resolution_reasoning,
        null as gainsight_type_name,
        null as gainsight_source,
        null as aisat_score
    from {{ ref('int_aws_email_interactions') }}

),

gainsight_interactions as (

    select
        interaction_key,
        conversation_key,
        channel,
        subject,
        organization_id,
        participants,
        participants_array,
        sender_email,
        sender_profile_id,
        start_at,
        end_at,
        interaction,
        url,
        ai_issues_summary as ai_conversation_summary,
        null as ai_root_cause_category,
        null as ai_root_cause_subcategory,
        null as ai_root_cause_summary,
        null as ai_root_cause_top_issues,
        null as ai_confidence_score,
        null as gong_call_spotlight_brief,
        null as gong_call_spotlight_key_points,
        null as gong_call_spotlight_next_steps,
        null as zendesk_type,
        null as zendesk_user_role,
        null as zendesk_brand_name,
        null as zendesk_via_channel,
        null as zendesk_csat_answer1,
        null as zendesk_csat_answer2,
        null as zendesk_csat_additional_feedback,
        null as salesforce_activity_owner_role,
        null as deel_ai_customer_sentiment_reasoning,
        null as deel_ai_agent_communication_reasoning,
        null as deel_ai_resolution_reasoning,
        type_name as gainsight_type_name,
        source as gainsight_source,
        null as aisat_score
    from {{ ref('int_gainsight_interactions') }}

),

main_union as (

    select *
    from gong_interactions

    union all

    select *
    from zendesk_interactions

    union all

    select *
    from deel_ai_interactions

    union all

    select *
    from salesforce_interactions

    union all

    select *
    from braze_interactions

    union all

    select *
    from hubspot_interactions

    union all

    select *
    from aws_interactions

    union all

    select *
    from gainsight_interactions

),

sentiments as ( -- Hotfix to fix duplicates

    select *
    from {{ ref('stg_data_science_deel__customer_conversation_interaction_sentiments') }}
    qualify row_number() over (partition by interaction_key order by saved_at desc) = 1

),

final as (

    select
        mu.*,
        bo.name as organization_name,
        sent.frustration as sentiment_score_frustration,
        sent.gratitude as sentiment_score_gratitude,
        sent.urgency as sentiment_score_urgency,
        sent.confusion as sentiment_score_confusion,
        sent.satisfaction as sentiment_score_satisfaction,
        sent.total_sentiment_score as sentiment_score_total_sentiment_score
    from main_union as mu
        left join {{ ref('base_organization') }} as bo
            on mu.organization_id::string = bo.organization_id::string
        left join sentiments as sent
            on mu.interaction_key::string = sent.interaction_key::string


)

select *
from final
