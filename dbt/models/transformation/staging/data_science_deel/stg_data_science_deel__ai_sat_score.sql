-- stg_data_science_deel__ai_sat_score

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
        ticket_id,
        deel_ai_conversation_id,

        -- Strings
        customer_sentiment_reasoning,
        agent_communication_reasoning,
        resolution_reasoning,
        operational_metrics_reasoning,
        customer_sentiment_suggestions,
        agent_communication_suggestions,
        resolution_suggestions,
        operational_metrics_suggestions,

        -- Numerics
        customer_sentiment_score,
        agent_communication_score,
        resolution_score,
        operational_metrics_score,
        final_score as final_sat_score,
        total_cost,

        -- Booleans

        -- Timestamps
        ticket_updated_at::timestamp as ticket_updated_at,
        saved_at::timestamp as sat_score_created_at

    from {{ source('data_science', 'ai_sat_score') }}
    qualify row_number() over (partition by ticket_id order by saved_at desc) = 1

)

select *
from final
