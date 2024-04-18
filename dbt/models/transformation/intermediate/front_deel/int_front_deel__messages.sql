-- int_front_deel__messages.sql

{{ config(
    materialized = 'table',
    schema = 'front',
    tags = ['front']
) }}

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
