-- int_zendesk_support_deel__tickets_comments.sql

{{ config(
    materialized = 'table',
    schema = 'zendesk_support',
    tags = ['zendesk_support'],
    enabled = false
) }}

with tickets as (
    select *
    from {{ ref('stg_zendesk_support_deel__tickets') }}
),

assignee_group as (
    select
        gm.user_id,
        count(distinct case when g.group_category in ('HR Experience') then gm.user_id end)
            as is_employee_experience,
        count(distinct case when g.group_category in ('Support L1', 'Support L2') then gm.user_id end) as is_customer_support,
        count(distinct case when g.group_category in ('Payroll') then gm.user_id end) as is_payroll
    from {{ ref('stg_zendesk_support_deel__groups_members') }} as gm
        left join {{ ref('stg_zendesk_support_deel__groups') }} as g
            on gm.group_id = g.group_id
    group by 1
),

chats_comments as (
    select
        tchat.audit_history_key as comment_id,
        tchat.ticket_id,
        tchat.actor_id as user_id,
        tchat.message as body,
        tchat.message_source as via_channel,
        false as is_facebook_comment,
        true as is_public,
        false as is_tweet,
        false as is_voice_comment,
        tchat.timestamp as created
    from
        {{ ref('stg_api_zendesk_support_deel__ticket_audit_event_history') }} as tchat
    where
        tchat.actor_type in ('agent', 'end-user') and tchat.type in ('ChatMessage', 'ChatFileAttachment')
        and tchat.event_id is not null
    qualify row_number() over (partition by tchat.ticket_id, comment_id order by tchat.timestamp asc) = 1
),

final as (
    select

        -- IDs
        tc.comment_id::string as comment_id,
        tc.ticket_id,
        tc.user_id,

        -- Strings
        tc.body,
        tc.via_channel,
        case
            when tc.user_id = t.requester_id then 'Requester'
            when iff(ag.user_id is not null, true, false) = true then 'Agent'
            else 'Other'
        end as comment_author_role,

        -- Numerics


        -- Booleans
        tc.is_facebook_comment,
        tc.is_public,
        tc.is_tweet,
        tc.is_voice_comment,
        iff(ag.user_id is not null, true, false) as is_deel_agent,
        iff(ag.is_employee_experience = 1, true, false) as is_employee_experience,
        iff(ag.is_customer_support = 1, true, false) as is_customer_support,
        iff(ag.is_payroll = 1, true, false) as is_payroll,

        -- Dates


        -- Timestamps
        tc.created

        -- Semi-structured data


    from
        {{ ref('stg_zendesk_support_deel__tickets_comments') }} as tc
        left join
            tickets as t
            on tc.ticket_id = t.ticket_id
        left join assignee_group as ag
            on tc.user_id = ag.user_id
    union all
    select

    -- IDs
        tchat.comment_id,
        tchat.ticket_id,
        tchat.user_id,

        -- Strings
        tchat.body,
        tchat.via_channel,
        case
            when tchat.user_id = t.requester_id then 'Requester'
            when iff(ag.user_id is not null, true, false) = true then 'Agent'
            else 'Other'
        end as comment_author_role,

        -- Numerics


        -- Booleans
        tchat.is_facebook_comment,
        tchat.is_public,
        tchat.is_tweet,
        tchat.is_voice_comment,
        iff(ag.user_id is not null, true, false) as is_deel_agent,
        iff(ag.is_employee_experience = 1, true, false) as is_employee_experience,
        iff(ag.is_customer_support = 1, true, false) as is_customer_support,
        iff(ag.is_payroll = 1, true, false) as is_payroll,

        -- Dates


        -- Timestamps
        tchat.created

        -- Semi-structured data

    from
        chats_comments as tchat
        left join
            tickets as t
            on tchat.ticket_id = t.ticket_id
        left join assignee_group as ag
            on tchat.user_id = ag.user_id
)

select *
from
    final
