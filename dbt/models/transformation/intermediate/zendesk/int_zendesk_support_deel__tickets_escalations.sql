--int_zendesk_support_deel__tickets_escalations.sql

{{ config(
    materialized = 'table',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with escalated_to_ex as (
    select
        tg.ticket_id,
        min(tg.updated) as escalated_to_ex_at
    from
        {{ ref('stg_zendesk_support_deel__tickets_tag_history') }} as tg  ---- deleted one unnecessary ref
    where tg.tag in ('escalate_to_emp_exp')
    group by 1
)

select distinct

    -- IDs
    e.ticket_id,

    -- Strings


    -- Numerics


    -- Booleans


    -- Dates


    -- Timestamps
    e.escalated_to_ex_at,
    first_value(comm.created) over (partition by comm.ticket_id order by comm.created) as first_ex_comment_created,
    first_value(comm.body) over (partition by comm.ticket_id order by comm.created) as first_ex_comment_body,
    first_value(u.signature) over (partition by comm.ticket_id order by comm.created) as first_ex_comment_signature,
    first_value(u.email) over (partition by comm.ticket_id order by comm.created) as first_ex_comment_email,
    count(comm.comment_id) over (partition by comm.ticket_id) as count_comments_from_ex,
    first_value(comm.created) over (partition by comm.ticket_id order by comm.created desc) as last_comment_created

    -- Semi-structured data


from escalated_to_ex as e
    left join {{ ref('stg_zendesk_support_deel__tickets_comments') }} as comm
        on
            e.ticket_id = comm.ticket_id
            and e.escalated_to_ex_at <= comm.created
            and comm.is_public = true
    left join {{ ref('stg_zendesk_support_deel__users') }} as u
        on comm.user_id = u.user_id
    left join {{ ref('stg_zendesk_support_deel__groups_members') }} as grm
        on u.user_id = grm.user_id
    left join {{ ref('stg_zendesk_support_deel__groups') }} as g
        on grm.group_id = g.group_id
where (g.name in ('Employee Experience L1', 'Employee Experience L2', 'Employee Experience', 'HR Experience') or comm.comment_id is null)
