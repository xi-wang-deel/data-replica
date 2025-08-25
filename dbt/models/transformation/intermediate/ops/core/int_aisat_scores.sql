-- int_aisat_scores.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['hourly']
) }}

with stg_zd_aisat_scores as (
    select *
    from {{ ref ('stg_data_science_deel__ai_sat_score') }}
),

stg_deel_ai_aisat_scores as (
    select *
    from {{ ref ('stg_data_science_deel__ai_sat_score_deel_ai') }}
),

final as (
    select
        -- Primary key
        {{ dbt_utils.generate_surrogate_key(['zd.ticket_id', 'ai.deel_ai_conversation_id']) }} as unique_key,

        -- IDs
        zd.ticket_id,
        ai.deel_ai_conversation_id,

        -- Strings
        --Deel AISAT = E2E customer experience (strict, client-perspective, product-owned). to track Deel’s global support experience quality.
        zd.customer_sentiment_reasoning as zd_customer_sentiment_reasoning,
        zd.agent_communication_reasoning as zd_agent_communication_reasoning,
        zd.resolution_reasoning as zd_resolution_reasoning,
        zd.operational_metrics_reasoning as zd_operational_metrics_reasoning,
        zd.customer_sentiment_suggestions as zd_customer_sentiment_suggestions,
        zd.agent_communication_suggestions as zd_agent_communication_suggestions,
        zd.resolution_suggestions as zd_resolution_suggestions,
        zd.operational_metrics_suggestions as zd_operational_metrics_suggestions,
        zd.is_enduser_disconnected_reasoning as zd_is_enduser_disconnected_reasoning,
        zd.is_escalated_by_agent_reasoning as zd_is_escalated_by_agent_reasoning,


        --Agent AISAT = agent performance fairness (agent-perspective, ops-owned). to evaluate/compare agents fairly.
        zd.agent_aisat_resolution_reasoning as zd_agent_aisat_resolution_reasoning,
        zd.agent_aisat_resolution_suggestions as zd_agent_aisat_resolution_suggestions,
        zd.agent_aisat_operational_metrics_reasoning as zd_agent_aisat_operational_metrics_reasoning,
        zd.agent_aisat_operational_metrics_suggestions as zd_agent_aisat_operational_metrics_suggestions,

        --DEEL AISAT FOR AI = E2E customer experience (strict, client-perspective, product-owned). to track Deel’s global support experience quality.

        ai.customer_sentiment_reasoning as ai_customer_sentiment_reasoning,
        ai.agent_communication_reasoning as ai_agent_communication_reasoning,
        ai.resolution_reasoning as ai_resolution_reasoning,
        ai.customer_sentiment_suggestions as ai_customer_sentiment_suggestions,
        ai.agent_communication_suggestions as ai_agent_communication_suggestions,
        ai.resolution_suggestions as ai_resolution_suggestions,

        -- Numerics
        zd.customer_sentiment_score as zd_customer_sentiment_score,
        zd.agent_communication_score as zd_agent_communication_score,
        zd.resolution_score as zd_resolution_score,
        zd.operational_metrics_score as zd_operational_metrics_score,
        zd.final_sat_score as zd_final_sat_score,
        zd.total_cost as zd_total_cost_usd,

        zd.agent_aisat_operational_metrics_score as zd_agent_aisat_operational_metrics_score,
        zd.agent_aisat_final_score as zd_agent_aisat_final_score,
        zd.agent_aisat_resolution_score as zd_agent_aisat_resolution_score,

        ai.customer_sentiment_score as ai_customer_sentiment_score,
        ai.agent_communication_score as ai_agent_communication_score,
        ai.resolution_score as ai_resolution_score,
        ai.final_sat_score as ai_final_sat_score,
        ai.total_cost as ai_total_cost_usd,

        round(coalesce(zd.final_sat_score, 0) + coalesce(ai.final_sat_score, 0), 2) as total_final_aisat_score,
        iff(zd.final_sat_score is not null, 1, 0) + iff(ai.final_sat_score is not null, 1, 0) as ticket_aisat_count,


        -- Booleans
        zd.is_enduser_disconnected as zd_is_enduser_disconnected,
        zd.is_escalated_by_agent as zd_is_escalated_by_agent,

        -- Timestamps
        zd.ticket_updated_at,
        zd.sat_score_created_at as zd_aisat_created_at,
        ai.sat_score_created_at as ai_aisat_created_at

    from stg_zd_aisat_scores as zd

        full outer join stg_deel_ai_aisat_scores as ai -- full outer join as there are records in both tables that don't exist in the other
            on zd.deel_ai_conversation_id = ai.deel_ai_conversation_id
)

select *
from final
