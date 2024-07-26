--int_zendesk_support_deel__tickets_base_conversation.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['zendesk_support']
) }}

with zd_users as (
    select *
    from {{ ref('int_zendesk_support_deel__users') }}
),

base_conversation as (
    select
        tc.ticket_id,
        tc.created,
        tc.body,
        case
            when tc.user_id = t.requester_id or u.role = 'end-user' then 'end-user'
            else 'agent'
        end as role,
        tc.user_id,
        'comment' as type,
        tc.is_public,
        row_number() over (partition by tc.ticket_id order by tc.created asc) as comment_sequence
    from
        {{ ref('stg_zendesk_support_deel__tickets_comments') }} as tc
        left join {{ ref('stg_zendesk_support_deel__tickets') }} as t
            on tc.ticket_id = t.ticket_id
        left join zd_users as u
            on tc.user_id = u.user_id
    union all
    select
        tchat.ticket_id,
        tchat.timestamp as created,
        tchat.message as body,
        tchat.actor_type as role,
        tchat.actor_id as user_id,
        'chat' as type,
        true as is_public,
        row_number() over (partition by tchat.ticket_id order by tchat.timestamp asc) as comment_sequence
    from
        {{ ref('stg_api_zendesk_support_deel__ticket_audit_event_history') }} as tchat
        --TRANSFORMATION.DBT_ZENDESK.ZD_TICKET_AUDIT_EVENT_HISTORY as tchat
        --{{ ref('zd_ticket_audit_event_history') }} as tchat
    where tchat.actor_type in ('agent', 'end-user') and tchat.type in ('ChatMessage', 'ChatFileAttachment')
)

select

    -- IDs
    {{ dbt_utils.generate_surrogate_key(['conversation.ticket_id', 'conversation.created', 'conversation.comment_sequence', 'conversation.type']) }}
        as unique_key,
    conversation.ticket_id,
    conversation.user_id,


    -- Strings
    conversation.role,
    conversation.type,
    conversation.body,


    -- Numerics
    conversation.comment_sequence,

    -- Booleans
    contains(users.group_categories, 'HR Experience') as is_employee_experience,
    (contains(users.group_categories, 'Support L1') or contains(users.group_categories, 'Support L2')) as is_customer_support,
    contains(users.group_categories, 'Payroll') as is_payroll,
    conversation.is_public,


    -- Dates


    -- Timestamps
    conversation.created

    -- Semi-structured data


from
    base_conversation as conversation
    left join zd_users as users
        on conversation.user_id = users.user_id
