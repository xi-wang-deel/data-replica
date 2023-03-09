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
),

resolution_events as (
    select
        coalesce(_session_id::string, session_id::string ) as _session_id,
        max(iff(event_action = 'Message' and message_contents ilike '%fully resolved your issue%', true, null)) as resolution_question1_seen,
        max(iff(event_action = 'Query' and message_contents ilike '%fully resolved your issue%', user_response, null)) as resolution_question1_answer,
        max(iff(event_action = 'Message' and message_contents ilike '%We''re sorry to hear that. Would you like to chat with another agent?%', true, null)) as resolution_question2_seen,
        max(iff(event_action = 'Query' and message_contents ilike '%We''re sorry to hear that. Would you like to chat with another agent?%', user_response, null)) as resolution_question2_answer

    from
         {{ ref('stg_heap_cohere_deel__chatbot_events') }}
    group by 1
)

select
    -- IDs
    ac._session_id,
    ac.zendesk_ticket_id,

    -- Strings
    ac.channel,
    ac.enduser_profile_type,
    ac.csat_status,
    ac.agent_email,
    ac.csat_category,
    ac.csat_reason,
    ac.csat_followup_answer,
    ac.csat_other_feedback,
    re.resolution_question1_answer,
    re.resolution_question2_answer,

    -- Numerics
    ac.csat_score,

    -- Booleans
    re.resolution_question1_seen,
    re.resolution_question2_seen,

    -- Dates


    -- Timestamps
    ac.created_at

from
    aggregated_csat_events as ac
left join resolution_events as re
    on re._session_id = ac._session_id
qualify row_number() over(partition by ac.zendesk_ticket_id order by ac.created_at asc) = 1






