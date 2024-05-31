-- fact_deel_ai_conversations.sql

{{
  config(
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'table',
    schema = 'deel_ai',
    tags = ['bi_daily']
  )
}}

select
    -- IDs
    {{ dbt_utils.generate_surrogate_key(['cc.conversation_content_id', 'c.conversation_id']) }} as conversation_pk_id,
    cc.conversation_content_id,
    c.conversation_id,
    c.organization_id,
    c.user_id,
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
    c.user_category,
    c.channel,
    c.worker_type,
    NULL AS items_in_interest, --temp fix
    NULL AS business_lines,    --temp fix
    NULL AS country_codes,     --temp fix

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
    FALSE as is_tagged,        --temp fix

    -- Dates
    -- Timestamps

    cc.feedback_opened_at,
    cc.feedback_review_started_at,
    cc.feedback_review_resolved_at,
    cc.feedback_review_closed_at,
    coalesce(cc.created_at, c.created_at) as created_at,
    cc.slack_message_sent_at

from {{ ref('stg_deel_wiki__conversations') }} as c
    inner join {{ ref('stg_deel_wiki__conversation_content') }} as cc
        on c.conversation_id = cc.conversation_id /* conversations without content will be excluded this INNER JOIN;
                                                  As of 2024 Jan, there are ~1% of conversations without contents due to bugs/network */

{#    left join {{ ref('stg_deel_wiki__conversation_tags') }} as tags#} --temp fix
{#        on cc.conversation_content_id = tags.conversation_content_id#}
