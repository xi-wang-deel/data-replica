--int_zendesk_support_deel__tickets_base_conversation.sql

{{ config(
    materialized = 'table',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with base_conversation as (
    select
        tc.ticket_id,
        tc.created,
        case
            when tc.user_id = t.requester_id or u.role = 'end-user' then 'end-user'
            else 'agent'
        end as role,
        tc.user_id,
        row_number() over (partition by tc.ticket_id order by tc.created asc) as comment_sequence
    from
        {{ ref('stg_zendesk_support_deel__tickets_comments') }} as tc
        left join {{ ref('stg_zendesk_support_deel__tickets') }} as t
            on tc.ticket_id = t.ticket_id
        left join {{ ref('stg_zendesk_support_deel__users') }} as u
            on tc.user_id = u.user_id
    where tc.is_public = 'TRUE' --and tc.is_deel_agent = 'TRUE'
    union all
    select
        tchat.ticket_id,
        tchat.timestamp as created,
        tchat.actor_type as role,
        tchat.actor_id as user_id,
        row_number() over (partition by tchat.ticket_id order by tchat.timestamp asc) as comment_sequence
    from
        {{ ref('stg_api_zendesk_support_deel__ticket_audit_event_history') }} as tchat
        --TRANSFORMATION.DBT_ZENDESK.ZD_TICKET_AUDIT_EVENT_HISTORY as tchat
        --{{ ref('zd_ticket_audit_event_history') }} as tchat
    where tchat.actor_type in ('agent', 'end-user') and tchat.type in ('ChatMessage', 'ChatFileAttachment')
)

select

    -- IDs
    ticket_id,
    user_id,


    -- Strings
    role,


    -- Numerics
    comment_sequence,

    -- Booleans


    -- Dates


    -- Timestamps
    created

    -- Semi-structured data


from
    base_conversation
