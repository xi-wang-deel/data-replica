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
        --Deel AISAT = E2E customer experience (strict, client-perspective, product-owned). to track Deel’s global support experience quality.
        customer_sentiment_reasoning,
        agent_communication_reasoning,
        resolution_reasoning,
        operational_metrics_reasoning,
        customer_sentiment_suggestions,
        agent_communication_suggestions,
        resolution_suggestions,
        operational_metrics_suggestions,
        is_user_disconnect_reasoning as is_enduser_disconnected_reasoning,
        is_escalated_by_agent_reasoning,

        --Agent AISAT = agent performance fairness (agent-perspective, ops-owned). to evaluate/compare agents fairly.
        agent_resolution_reasoning as agent_aisat_resolution_reasoning,
        agent_resolution_suggestions as agent_aisat_resolution_suggestions,
        agent_operational_metrics_reasoning as agent_aisat_operational_metrics_reasoning,
        agent_operational_metrics_suggestions as agent_aisat_operational_metrics_suggestions,

        -- Numerics
        customer_sentiment_score,
        agent_communication_score,
        resolution_score,
        operational_metrics_score,
        final_score as final_sat_score,
        total_cost,

        agent_operational_metrics_score as agent_aisat_operational_metrics_score,
        agent_final_score as agent_aisat_final_score,
        agent_resolution_score as agent_aisat_resolution_score,

        -- Booleans
        is_user_disconnect as is_enduser_disconnected,
        is_escalated_by_agent,

        -- Timestamps
        ticket_updated_at::timestamp as ticket_updated_at,
        saved_at::timestamp as sat_score_created_at

    from {{ source('data_science', 'ai_sat_score') }}
    qualify row_number() over (partition by ticket_id order by saved_at desc) = 1

)

select *
from final
