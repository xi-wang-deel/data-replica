-- stg_data_science_deel__ai_sat_score_deel_ai

{{
  config(
    materialized = 'view',
    schema = 'data_science_deel',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        deel_ai_conversation_id,
        ticket_id,

        -- Strings
        customer_sentiment_reasoning,
        agent_communication_reasoning,
        resolution_reasoning,
        customer_sentiment_suggestions,
        agent_communication_suggestions,
        resolution_suggestions,

        -- Numerics
        customer_sentiment_score,
        agent_communication_score,
        resolution_score,
        final_score as final_sat_score,
        total_cost,

        -- Booleans

        -- Timestamps
        ticket_updated_at::timestamp as ticket_updated_at,
        saved_at::timestamp as sat_score_created_at

    from {{ source('data_science', 'ai_sat_score_deel_ai') }}
)

select *
from final
