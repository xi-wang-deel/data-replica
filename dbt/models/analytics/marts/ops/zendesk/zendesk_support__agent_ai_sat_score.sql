--zendesk_support__agent_ai_sat_score

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'zendesk',
    tags = ['zendesk_support']
) }}

with ai_sat_scores as (
    select *
    from {{ ref('stg_data_science_deel__ai_sat_score') }}
    qualify row_number() over (partition by ticket_id order by final_sat_score desc) = 1 -- to remove duuplicates from source until is fixed by deel ai team

),

zd_tickets as (
    select
        ticket_id,
        csat_owner_agent_id,
        csat_agent_email,
        agent_csat_score
    from {{ ref('int_zendesk_support_deel__tickets') }}
),

zd_users as (
    select
        user_id,
        name,
        email
    from {{ ref('int_zendesk_support_deel__users') }}
),

final as (
    select

        -- IDs
        ai_sat_scores.ticket_id,
        ai_sat_scores.deel_ai_conversation_id,
        zd_tickets.csat_owner_agent_id,

        -- Strings
        zd_users.email as csat_agent_email,
        ai_sat_scores.customer_sentiment_reasoning,
        ai_sat_scores.agent_communication_reasoning,
        ai_sat_scores.resolution_reasoning,
        ai_sat_scores.operational_metrics_reasoning,
        ai_sat_scores.customer_sentiment_suggestions,
        ai_sat_scores.agent_communication_suggestions,
        ai_sat_scores.resolution_suggestions,
        ai_sat_scores.operational_metrics_suggestions,
        is_enduser_disconnected_reasoning,
        is_escalated_by_agent_reasoning,

        -- Numerics
        ai_sat_scores.customer_sentiment_score,
        ai_sat_scores.agent_communication_score,
        ai_sat_scores.resolution_score,
        ai_sat_scores.operational_metrics_score,
        ai_sat_scores.final_sat_score,
        zd_tickets.agent_csat_score,

        -- Booleans
        is_enduser_disconnected,
        is_escalated_by_agent,

        -- Timestamps
        ai_sat_scores.ticket_updated_at,
        ai_sat_scores.sat_score_created_at

    from ai_sat_scores
        left join zd_tickets
            on ai_sat_scores.ticket_id = zd_tickets.ticket_id
        left join zd_users
            on zd_tickets.csat_owner_agent_id = zd_users.user_id
)

select *
from final
