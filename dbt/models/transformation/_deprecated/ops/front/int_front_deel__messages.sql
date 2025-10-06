-- int_front_deel__messages.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['front'],
    enabled = false
) }}

{% set visa_mapping = {
    'O1A': 'O-1A',
    'O1B': 'O-1B',
    'H1B': 'H-1B',
    'L1A': 'L-1A',
    'L1B': 'L-1B',
    'EB1A': 'EB-1A',
    'EB1C': 'EB-1C',
    'EB1': 'EB-1',
    'EB2': 'EB-2',
    'E3': 'E-3',
    'B1': 'B-1',
    'I485': 'I-485',
    'I539': 'I-539',
    'EAD': 'EAD',
    'TN': 'TN',
    'AOS': 'AOS',
    'F1STEMOPT': 'F1 STEM OPT',
    'STEMOPT': 'STEM OPT',
    'GreenCard': 'Green Card'
} %}

with messages as (
    select *
    from {{ ref('stg_front_deel__message') }}
),

attachments as (
    select *
    from {{ ref('stg_front_deel__attachment') }}
),

messages_export_base as (
    select *
    from {{ ref('stg_front_deel__messages_export') }}
),

message_recipients as (
    select *
    from {{ ref('stg_front_deel__message_recipient') }}
),

message_analytics as (
    select distinct
        message_id,
        portal_message_id,
        conversation_segment_id,
        reaction_time_secs,
        total_reply_time_secs,
        handle_time_secs,
        response_time_secs,
        is_in_business_hours,
        is_first_response

    from messages_export_base
),

message_attachments as (
    select
        message_id,
        count(*) as attachment_count,
        listagg(distinct attachment_type, ', ') within group (order by attachment_type) as attachment_types

    from
        attachments

    group by 1
),

onboarding_case_assignment as (
/*
This CTE assigns a "onboarding_case id" to each message. We will use this in a downstream "onboarding_cases" model.
Cases are determined by using certain strings in the message body to identify the start and end of the case.
Given that this start and end can be in different conversations, we use the message recipient contact to determine which messages belong to a case.
    */
    select distinct
        m.message_id,
        r.contact_id,
        r.message_recipient_account,
        first_value(iff(m.is_first_message_in_onboarding_case = true, m.message_id, null)) ignore nulls
            over (partition by r.contact_id order by m.message_created_at)
            as first_message_in_onboarding_case_id,
        first_value(iff(m.is_last_message_in_onboarding_case = true, m.message_id, null)) ignore nulls
            over (partition by r.contact_id order by m.message_created_at)
            as last_message_in_onboarding_case_id,
        first_value(iff(m.is_first_message_in_onboarding_case = true, m.message_created_at, null)) ignore nulls
            over (partition by r.contact_id order by m.message_created_at)
            as first_message_in_onboarding_case_created_at,
        first_value(iff(m.is_last_message_in_onboarding_case = true, m.message_created_at, null)) ignore nulls
            over (partition by r.contact_id order by m.message_created_at)
            as last_message_in_onboarding_case_created_at,
        -- standardising the message blurb to take into account typos and excess spaces
        replace(replace(m.message_blurb, '-'), ' ') as message_blurb_cleaned,
        -- case statement to search for specific visa types in the text body. These are defined above in the "set" field and take into account spelling errors/typos
        case
            {% for search_term, visa in visa_mapping.items() %}
                when contains(message_blurb_cleaned, '{{ search_term }}')
                    then '{{ visa }}'
            {% endfor %}
        end as visa_type_base,
        first_value(iff(m.is_first_message_in_onboarding_case = true, visa_type_base, null)) ignore nulls
            over (partition by r.contact_id order by m.message_created_at)
            as visa_type,
        case
            -- case ID is only relevant for messages between the start and end date of the case
            when
                (m.message_created_at >= first_message_in_onboarding_case_created_at)
                and (m.message_created_at <= last_message_in_onboarding_case_created_at or last_message_in_onboarding_case_created_at is null)
                then {{ dbt_utils.generate_surrogate_key(['first_message_in_onboarding_case_id', 'last_message_in_onboarding_case_id']) }}
        end as onboarding_case_id,
        row_number() over (partition by m.message_id order by r.message_recipient_account) as message_recipient_rank

    from messages as m
        inner join message_recipients as r
            on
                m.message_id = r.message_id
                and r.message_recipient_role = 'to'
                and r.is_deel_recipient = false
                and r.is_legalpad_recipient = false

    qualify message_recipient_rank = 1 -- a few messages have 2 relevant contacts, take the first of these
),

recipients as (
    select
        message_id,
        -- only one "from" recipient per message
        max(iff(message_recipient_role = 'from', message_recipient_account, null)) as message_from_email,
        count(distinct iff(message_recipient_role = 'to', contact_id, null)) as message_recipient_count

    from
        message_recipients

    group by 1
),

final as (
    select
        -- IDs
        m.message_id,
        m.conversation_id,
        a.conversation_segment_id,
        m.author_id,
        a.portal_message_id,
        c.first_message_in_onboarding_case_id,
        c.last_message_in_onboarding_case_id,
        c.onboarding_case_id,

        -- Strings
        m.message_type,
        m.message_blurb,
        iff(m.is_message_inbound, 'inbound', 'outbound') as message_direction,
        lag(message_direction) over (partition by m.conversation_id order by m.message_created_at) as previous_message_direction,
        lead(message_direction) over (partition by m.conversation_id order by m.message_created_at) as next_message_direction,
        att.attachment_types,
        c.message_recipient_account as onboarding_case_recipient_email,
        r.message_from_email,
        c.visa_type as onboarding_case_visa_type,

        -- Numerics
        att.attachment_count,
        a.handle_time_secs,
        r.message_recipient_count,

        -- Booleans
        m.is_first_message_in_onboarding_case,
        m.is_last_message_in_onboarding_case,

        -- Dates

        -- Timestamps
        m.message_created_at,
        case
            when m.is_message_inbound
                then
                    min(case when m.is_message_inbound = false then m.message_created_at end)
                        over (partition by m.conversation_id order by m.message_created_at rows between current row and unbounded following)
        end as next_replied_at,
        case
            when m.is_message_inbound = false
                then
                    max(case when m.is_message_inbound = true then m.message_created_at end)
                        over (partition by m.conversation_id order by m.message_created_at rows between unbounded preceding and current row)
        end as previous_incoming_message_at,
        c.first_message_in_onboarding_case_created_at,
        c.last_message_in_onboarding_case_created_at

    -- Semi-structured data

    from
        messages as m
        left join message_attachments as att
            on m.message_id = att.message_id
        left join message_analytics as a
            on m.message_id = a.message_id
        left join onboarding_case_assignment as c
            on
                m.message_id = c.message_id
                and c.onboarding_case_id is not null
        left join recipients as r
            on m.message_id = r.message_id
)

select *
from final
