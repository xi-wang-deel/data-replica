-- fact_ai_copilot_responses

{{
  config(
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'table',
    schema = 'deel_ai',
    tags = ['hourly']
  )
}}

with responses as (

    select
        suggested_response_id,
        conversation_content_id,
        suggested_ai_response,
        feedback,
        is_response_accepted,
        created_at,
        updated_at

    from {{ ref('stg_deel_wiki__suggested_responses') }}

),

conversation_messages as (

    select
        conversation_content_id,
        conversation_id
    from {{ ref('int_deel_ai_conversation_messages') }}

),

final as (

    select
        responses.suggested_response_id,
        responses.conversation_content_id,
        conversation_messages.conversation_id,
        responses.suggested_ai_response,
        responses.feedback,
        responses.is_response_accepted,
        responses.created_at,
        responses.updated_at

    from responses
        inner join conversation_messages
            on responses.conversation_content_id = conversation_messages.conversation_content_id

)

select *
from final
