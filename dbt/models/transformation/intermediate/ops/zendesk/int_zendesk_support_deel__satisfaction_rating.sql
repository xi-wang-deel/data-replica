--int_zendesk_support_deel__satisfaction_rating

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['zendesk_support']
) }}

with
zd_users as (
    select *
    from {{ ref('stg_zendesk_support_deel__users') }}
),

{#amplitude_csat_events as (
    select *
    from {{ ref('int_amplitude_cohere_deel__csat_events') }}
    where csat_score is not null
),#}

legacy_csat_scores as (
    select *
    from {{ ref('legacy_csat_scores') }}
),

joined as (
    select
        ticket_id::string as ticket_id,
        null as channel,
        null as enduser_profile_type,
        csat_agent_email,
        csat_source,
        csat_reason,
        csat_other_feedback,
        csat_agent_csat_followup as csat_followup_answer,
        csat_score,
        csat_inserted_at
    from legacy_csat_scores

{#    union all

    select
        zendesk_ticket_id::string as ticket_id,
        channel,
        enduser_profile_type,
        agent_email as csat_agent_email,
        'Amplitude' as csat_source,
        csat_reason,
        csat_other_feedback,
        csat_followup_answer,
        csat_score,
        created_at as csat_inserted_at
    from
        amplitude_csat_events#}
),

final as (
    select
        -- IDs
        csat.ticket_id,
        u.user_id::string as csat_owner_agent_id,

        -- Strings
        csat.channel,
        csat.enduser_profile_type,
        csat.csat_source,
        csat.csat_agent_email,
        csat.csat_reason,
        csat.csat_followup_answer,
        csat.csat_other_feedback,

        -- Numerics
        csat.csat_score,

        -- Booleans

        -- Dates


        -- Timestamps
        csat.csat_inserted_at

    from joined as csat

        left join zd_users as u
            on csat.csat_agent_email = u.email
)

select *
from final
