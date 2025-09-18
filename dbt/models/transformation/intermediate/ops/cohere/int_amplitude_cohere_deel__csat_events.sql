--int_amplitude_cohere_deel__csat_events

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['daily']
) }}

with events_base_table as (
    select *
    from
        {{ ref('int_amplitude_events') }}
    where
        event_action = 'Survey'
        and event_area in ('App', 'Email')
        and event_at >= '2023-10-10'
),

csat_events as (
    select
        coalesce(_session_id::string, amplitude_id::string, session_id::string) as _session_id,
        agent_email,
        iff(event_area = 'App', 'Chat', event_area) as channel,
        category as csat_category,
        iff(listagg(distinct event_category, ', ') within group (order by event_category) ilike '%Submit%', 'Replied', 'Offered') as csat_status,
        max(account_type) as enduser_profile_type,
        max(iff(prompt_type = 'AGENT_CSAT_SCORE', response_value, null)) as csat_score,
        max(iff(prompt_type = 'AGENT_CSAT_REASON', response_value, null)) as csat_reason,
        max(iff(prompt_type in ('FOLLOW_UP_ANSWER_POSITIVE', 'FOLLOW_UP_ANSWER_NEGATIVE'), response_value, null)) as csat_followup_answer,
        max(iff(prompt_type = 'OTHER_FEEDBACK', response_value, null)) as csat_other_feedback,
        min(iff(agent_email is not null and response_value is not null, zendesk_ticket_id, null)) as survey_zendesk_ticket_id,
        max(event_at) as created_at

    from
        events_base_table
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
        b.csat_status,
        b.created_at,
        b.survey_zendesk_ticket_id,
        max(e.zendesk_ticket_id) as session_zendesk_ticket_id_for_missing_cases

    from
        csat_events as b
        left join events_base_table as e
            on b._session_id = e._session_id and e.event_area = 'App'
    group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12
    union distinct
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
        b.csat_status,
        b.created_at,
        b.survey_zendesk_ticket_id,
        max(e.zendesk_ticket_id) as session_zendesk_ticket_id_for_missing_cases

    from
        csat_events as b
        left join events_base_table as e
            on e.event_uuid::string = b._session_id::string and e.event_area = 'Email'
    group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12
),

resolution_events as (
    select
        coalesce(_session_id::string, session_id::string) as _session_id,
        max(iff(event_action = 'Message' and prompt ilike '%fully resolved your issue%', true, null)) as resolution_question1_seen,
        max(iff(event_action = 'Query' and prompt ilike '%fully resolved your issue%', response_value, null)) as resolution_question1_answer,
        max(
            iff(
                event_action = 'Message' and prompt ilike '%We''re sorry to hear that. Would you like to chat with another agent?%',
                true,
                null
            )
        ) as resolution_question2_seen,
        max(
            iff(
                event_action = 'Query' and prompt ilike '%We''re sorry to hear that. Would you like to chat with another agent?%',
                response_value,
                null
            )
        ) as resolution_question2_answer

    from
        events_base_table
    group by 1
),

final as (

    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['ac._session_id', 'ac.survey_zendesk_ticket_id', 'ac.session_zendesk_ticket_id_for_missing_cases']) }}
            as unique_key,
        ac._session_id,
        coalesce(ac.survey_zendesk_ticket_id, ac.session_zendesk_ticket_id_for_missing_cases) as zendesk_ticket_id,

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
            on ac._session_id = re._session_id
    qualify row_number() over (partition by zendesk_ticket_id order by ac.created_at asc) = 1
)

select *
from final
