{{ config(
    materialized = "table",
    schema = "cohere",
    tags = ["hourly"],
) }}

with csat_events as (
    select
        coalesce(_session_id::string, session_id::string ) as _session_id,
        agent_email,
        channel,
        csat_category,
        listagg(distinct event_category, ', ') within group (order by event_category) as survey_events,
        max(enduser_profile_type) as enduser_profile_type,
        max(iff(prompt_id = 'AGENT_CSAT_SCORE', response_value, null)) as csat_score,
        max(iff(prompt_id = 'AGENT_CSAT_REASON', response_value, null)) as csat_reason,
        max(iff(prompt_id in ('FOLLOW_UP_ANSWER_POSITIVE', 'FOLLOW_UP_ANSWER_NEGATIVE'), response_value, null)) as csat_followup_answer,
        max(iff(prompt_id = 'OTHER_FEEDBACK', response_value, null)) as csat_other_feedback

    from
         {{ ref('stg_heap_cohere_deel__chatbot_events') }}
    where event_action = 'Survey'
    group by 1, 2, 3, 4
),

aggregated_csat_events as (
    select
        b._session_id,
        b.agent_email,
        b.channel,
        b.csat_category,
        b.enduser_profile_type,
        b.csat_score,
        b.csat_reason,
        b.csat_followup_answer,
        b.csat_other_feedback,
        iff(b.survey_events ilike '%Submit%', 'Replied', 'Offered') as csat_status,
        max(e.created_at) as created_at,
        min(e.zendesk_ticket_id) as zendesk_ticket_id

    from
        csat_events as b
    left join {{ ref('stg_heap_cohere_deel__chatbot_events') }} as e
        on e._session_id = b._session_id and e.channel = 'Chat'
        or e.session_id::string = b._session_id::string and e.channel = 'Email'
    group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10
)

select
    -- IDs
    _session_id,
    zendesk_ticket_id,

    -- Strings
    channel,
    enduser_profile_type,
    csat_status,
    agent_email,
    csat_category,
    csat_reason,
    csat_followup_answer,
    csat_other_feedback,

    -- Numerics
    csat_score,

    -- Booleans


    -- Dates


    -- Timestamps
    created_at

from
    aggregated_csat_events
qualify row_number() over(partition by zendesk_ticket_id order by created_at asc) = 1






