{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

with tc as (
    select
        zd_tickets_comment.ticket_id,
        zd_tickets_comment.created,
        row_number() over (partition by zd_tickets_comment.ticket_id order by zd_tickets_comment.created asc) as comment_sequence
    from {{ ref('zd_tickets_comment') }} as zd_tickets_comment
    left join {{ ref('zd_users') }} as zd_users
        on zd_tickets_comment.user_id = zd_users.id
    where zd_tickets_comment.public = 'TRUE' and zd_tickets_comment.is_deel_agent = 'TRUE' and zd_tickets_comment.comment_author_role != 'Requester'
       and (zd_users.role = 'agent' or zd_users.role is null)
)

select
    tfh.ticket_id,
    coalesce(min(case when tfh.field_name = 'assignee_id' then tfh.updated end), tc.created, max(case when tfh.field_name = 'status' and tfh.value = 'solved' then tfh.updated end)) as chats_proxy_first_assigment,
    case
      when
          (min(tchat.chat_first_response) > tc.created or min(tchat.chat_first_response) is null)
          then coalesce(tc.created, max(case when tfh.field_name = 'status' and tfh.value = 'solved' then tfh.updated end), max(case when tfh.field_name = 'status' and tfh.value = 'closed' then tfh.updated end))
      when
          (min(tchat.chat_first_response) < tc.created or tc.created is null)
          then coalesce( min(tchat.chat_first_response), max(case when tfh.field_name = 'status' and tfh.value = 'solved' then tfh.updated end), max(case when tfh.field_name = 'status' and tfh.value = 'closed' then tfh.updated end))
    end as first_response,
    min(case when tfh.field_name = 'status' and tfh.value in ('hold', 'closed', 'solved' ) and (tfh.user_role = 'agent' or tfh.is_support_l1_group = 'Yes') then tfh.updated end) as first_updated_status,
    max(case when tfh.field_name = 'status' then tfh.updated end) as last_updated_status,
    max(case when tfh.field_name = 'assignee_id' then tfh.updated end) as last_updated_by_assignee,
    max(case when tfh.field_name = 'requester_id' then tfh.updated end) as last_updated_by_requester,
    max(case when tfh.field_name = 'status' and tfh.value = 'solved' then tfh.updated end) as solved,
    min(case when tfh.field_name = 'status' and tfh.value = 'solved' then tfh.updated end) as first_solved,
    min(case when tfh.field_name = 'status' and tfh.value in ('solved', 'closed') then tfh.updated end) as first_solved_or_closed,
    min(case when tfh.field_name = 'status' and tfh.value = 'solved' and (tfh.updated > te.escalated_at or te.escalated_at is null) then tfh.updated end) as first_solved_by_ex,
    max(case when tfh.field_name = 'status' and tfh.value = 'closed' then tfh.updated end) as closed,
    min(case when tfh.field_name = 'status' and tfh.value = 'closed' and tfh.updated > tc.created then tfh.updated end) as first_closed,
    min(case when tfh.field_name = 'status' and tfh.value = 'closed' and (tfh.updated > te.escalated_at or te.escalated_at is null) then tfh.updated end) as first_closed_by_ex,
    max(tfh.updated) as updated,
    min(case when tfh.field_name = 'assignee_id' then tfh.updated end) as initially_assigned,
    min(case when tfh.field_name = 'assignee_id' and (tfh.updated > te.escalated_at or te.escalated_at is null) then updated end) as initially_assigned_to_ex,
    sum(case when tfh.field_name = 'assignee_id' then 1 else 0 end) as number_of_assignee_changes,
    count(distinct case when tfh.field_name = 'assignee_id' then tfh.value end) as number_of_distinct_assignees,
    count(distinct case when tfh.field_name = 'group_id' then tfh.value end) as number_of_distinct_groups
from {{ ref('zd_tickets_field_history') }} as tfh
left join tc
    on tc.ticket_id = tfh.ticket_id and tc.comment_sequence = 1
left join
{{ ref('zd_tickets_chats') }} as tchat
    on tchat.ticket_id = tfh.ticket_id
left join
{{ ref('zd_tickets_escalations') }} as te
    on te.ticket_id = tfh.ticket_id
group by tfh.ticket_id, tc.created