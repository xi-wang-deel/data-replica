-- fact_deel_ai_conversations.sql

{{
  config(
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'table',
    schema = 'deel_ai',
    tags = ['daily']
  )
}}

select
    -- IDs
    cc.conversation_content_id,
    c.conversation_id,
    {{ dbt_utils.generate_surrogate_key(['cc.conversation_content_id', 'c.conversation_id']) }} as conversation_pk_id,
    c.organization_id,
    c.user_ref as user_id,
    c.profile_id,
    -- Strings
    cc.question,
    cc.answer,
    cc.status,
    cc.feedback,
    cc.feedback_group,
    cc.gpt_type,
    cc.ai_type,
    c.user_type,
    c.profile_type,
    case
        when
            lower(c.user_type) = 'deel_user' and (c.profile_type is null or c.profile_type = 'client')
            or lower(c.user_type) = 'slack_external_user'
            then 'client'

        when
            lower(c.user_type) = 'deel_admin'
            or lower(c.user_type) = 'deel_slack'
            or lower(c.user_type) = 'zapier_user'
            or lower(c.user_type) = 'extension_user'
            then 'internal'

        when lower(c.user_type) = 'deel_user' and c.profile_type = 'employee' then 'employee'
        else 'unknown'
    end as user_category,

    case
        when lower(c.user_type) = 'deel_slack' or lower(c.user_type) = 'slack_external_user' then 'slack'
        when lower(c.user_type) = 'zapier_user' then 'zapier'
        else 'app'
    end as channel,

    -- Numerics
    cc.feedback_score,
    cc.feedback_last_response_time,
    cc.feedback_total_response_time,
    cc.feedback_close_time,
    cc.routing_cost,
    cc.answer_generation_cost,
    cc.cost_per_query,
    -- Booleans
    cc.is_reviewed,
    cc.is_answered,
    cc.is_advanced,
    cc.is_cached,
    -- Dates
    -- Timestamps
    cc.feedback_opened_at,
    coalesce(cc.created_at, c.created_at) as created_at,
    cc.slack_message_sent_at

from {{ ref('stg_deel_wiki__conversations') }} as c
    inner join {{ ref('stg_deel_wiki__conversation_content') }} as cc
        on c.conversation_id = cc.conversation_id
--conversations without content will be excluded this INNER JOIN; As of 2024 Jan, there are ~1% of conversations without contents due to bugs / network
