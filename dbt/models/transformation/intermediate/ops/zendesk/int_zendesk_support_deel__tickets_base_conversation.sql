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

ticket_comments as (
    select *
    from {{ ref('stg_zendesk_support_deel__tickets_comments') }}
),

attachments as (
    select *
    from {{ ref('stg_zendesk_support_deel__tickets_comment_attachment') }}
),

comments_has_attachments as (
    select
        tc.ticket_id,
        tc.comment_id,
        count(att.attachment_id) as number_of_attachments
    from
        ticket_comments as tc
        left join attachments as att
            on tc.comment_id = att.ticket_comment_id
    group by 1, 2
),

base_conversation as (
    select
        tc.comment_id::string as message_id,
        null as chat_id,
        tc.ticket_id,
        tc.created,
        tc.body,
        case
            when tc.user_id = t.requester_id or u.role = 'end-user' then 'end-user'
            else 'agent'
        end as role_base,
        tc.user_id,
        'comment' as type,
        tc.is_public,
        attach.number_of_attachments
    from
        ticket_comments as tc
        left join {{ ref('stg_zendesk_support_deel__tickets') }} as t
            on tc.ticket_id = t.ticket_id
        left join comments_has_attachments as attach
            on tc.comment_id = attach.comment_id
        left join zd_users as u
            on tc.user_id = u.user_id
    union all
    select
        tchat.audit_history_key as message_id,
        tchat.chat_id,
        tchat.ticket_id,
        tchat.timestamp as created,
        tchat.message as body,
        tchat.actor_type as role_base,
        tchat.actor_id as user_id,
        'chat' as type,
        true as is_public,
        iff(tchat.type = 'ChatFileAttachment', 1, 0) as number_of_attachments
    from
        {{ ref('stg_api_zendesk_support_deel__ticket_audit_event_history') }} as tchat
    where tchat.actor_type in ('agent', 'end-user') and tchat.type in ('ChatMessage', 'ChatFileAttachment')
),

comments_with_lags as (
    select
        *,
        case
            when is_public = true
                then lag(role_base) over (partition by ticket_id, is_public order by created)
        end as previous_public_user_role,
        lag(role_base) over (partition by ticket_id order by created) as previous_user_role,
        lag(user_id) over (partition by ticket_id order by created) as previous_user_id,
        lag(created) over (partition by ticket_id order by created) as previous_comment_created_at,
        -- this creates a flag to indicate when a comment is NOT a consecutive comment by the same user.
        -- we use this in the next two CTEs to create a rolling count of consecutive comments
        case
            when
                previous_user_id = user_id
                and datediff(hour, previous_comment_created_at, created) > 2
                then 0
            else 1
        end as is_not_user_consecutive_message_after_2hs,
        coalesce(previous_user_role = role_base, false) as is_consecutive_user_role,
        coalesce(previous_public_user_role = role_base and is_public = true, false) as is_consecutive_public_user_role
    from
        base_conversation
),

assign_consecutive_comment_group as (
    select
        *,
        sum(is_not_user_consecutive_message_after_2hs)
            over (partition by ticket_id order by created rows unbounded preceding)
            as consecutive_comment_group
    from
        comments_with_lags
),

final as (

    select

        -- IDs
        {{ dbt_utils.generate_surrogate_key(
            ['conversation.ticket_id', 'conversation.created', 'conversation.message_id', 'conversation.type']
        ) }} as unique_key,
        conversation.ticket_id,
        conversation.user_id,
        users.slack_user_id,
        conversation.message_id,
        conversation.chat_id,


        -- Strings
        conversation.role_base as role,
        users.email as user_email,
        conversation.type,
        conversation.body,
        users.name as user_name,


        -- Numerics
        conversation.number_of_attachments,
        -- Count rows within each consecutive_comment_group for consecutive comments by the same user_id after 2 hours
        row_number()
            over (partition by conversation.ticket_id, conversation.consecutive_comment_group order by conversation.created)
            as consecutive_comments_by_user_after_2hs,


        -- Booleans
        coalesce(contains(users.group_categories, 'HR Experience'), false) as is_employee_experience,
        coalesce(contains(users.group_categories, 'L1 Support') or contains(users.group_categories, 'L2 Support'), false) as is_customer_support,
        coalesce(contains(users.group_categories, 'Payroll'), false) as is_payroll,
        conversation.is_public,
        (consecutive_comments_by_user_after_2hs > 1) as is_user_followup_after_2hs,
        conversation.is_consecutive_user_role,
        conversation.is_consecutive_public_user_role,
        row_number()
            over (partition by conversation.ticket_id order by conversation.created desc) = 1
            as is_last_comment_on_ticket,

        -- Dates


        -- Timestamps
        conversation.created

        -- Semi-structured data


    from
        assign_consecutive_comment_group as conversation
        left join zd_users as users
            on conversation.user_id = users.user_id
)

select *
from final
