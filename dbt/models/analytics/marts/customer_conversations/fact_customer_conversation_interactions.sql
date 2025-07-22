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
        start_at,
        end_at,
        interaction,
        url,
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
        null as deel_ai_resolution_reasoning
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
        start_at,
        end_at,
        interaction,
        url,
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
        null as deel_ai_resolution_reasoning
    from {{ ref('int_zendesk_interactions') }}

),

salesforce_interactions as (

    select
        interaction_key,
        conversation_key,
        channel,
        subject,
        organization_id,
        participants,
        start_at,
        end_at,
        interaction,
        null as url,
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
        null as deel_ai_resolution_reasoning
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
        start_at,
        end_at,
        interaction,
        url,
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
        resolution_reasoning as deel_ai_resolution_reasoning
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
        start_at,
        end_at,
        interaction,
        null as url,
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
        null as deel_ai_resolution_reasoning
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
        start_at,
        end_at,
        interaction,
        null as url,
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
        null as deel_ai_resolution_reasoning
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
        start_at,
        end_at,
        interaction,
        null as url,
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
        null as deel_ai_resolution_reasoning
    from {{ ref('int_aws_email_interactions') }}

),

final as (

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

)

select *
from final
