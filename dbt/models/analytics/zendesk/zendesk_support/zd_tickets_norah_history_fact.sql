{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

with base as (
  select
    tfh.ticket_id,
    min(case when tfh.field_name = 'group_id' and tfh.value = '4758284541329' then tfh.updated end) as first_sent_to_norah
  from
    {{ ref('zd_tickets_field_history') }} as tfh
  group by 1
),

tc as (
  select
    tc.ticket_id,
    tc.created,
    row_number() over (partition by tc.ticket_id order by tc.created asc) as comment_sequence
  from {{ ref('zd_tickets_comment') }} as tc
  left join {{ ref('zd_users') }} as zd_users
    on tc.user_id = zd_users.id
  left join base as b
    on b.ticket_id = tc.ticket_id
  where tc.public = 'TRUE' and tc.is_deel_agent = 'TRUE' and (tc.is_customer_support = 'TRUE' or tc.is_employee_experience = 'TRUE')  --and (zd_users.role = 'agent' or zd_users.role is null)
        and tc.user_id != 384005931138
       and tc.created > b.first_sent_to_norah
)

select
  tfh.ticket_id,
  min(b.first_sent_to_norah) as first_sent_to_norah,
  min(case when tfh.field_name = 'assignee_id' then tfh.updated end) as initially_assigned,
  coalesce(tc.created, max(case when tfh.field_name = 'status' and tfh.value = 'solved' then tfh.updated end), max(case when tfh.field_name = 'status' and tfh.value = 'closed' then tfh.updated end)) as first_response,
  min(case when tfh.field_name = 'status' and tfh.value in ( 'hold', 'closed', 'solved' ) and (tfh.user_role = 'agent' or tfh.is_support_l1_group = 'Yes') then tfh.updated end) as first_updated_status,
  min(case when tfh.field_name = 'status' and tfh.value = 'solved' then tfh.updated end) as first_solved,
  max(case when tfh.field_name = 'status' and tfh.value = 'solved' then tfh.updated end) as last_solved,
  min(case when tfh.field_name = 'status' and tfh.value = 'closed' and tfh.updated > tc.created then tfh.updated end) as first_closed,
  max(case when tfh.field_name = 'status' and tfh.value = 'closed' then tfh.updated end) as max_closed,
  min(case when tfh.field_name = 'status' and tfh.value in ('solved', 'closed') then tfh.updated end) as first_solved_or_closed,
  min(case when tfh.field_name = 'status' and tfh.value in ('solved', 'closed') and (tfh.updated > te.escalated_at or te.escalated_at is null) then tfh.updated end) as first_solved_by_cx,
  max(case when tfh.field_name = 'status' and tfh.value in ('solved') and (tfh.updated > te.escalated_at or te.escalated_at is null) then tfh.updated end) as last_solved_by_cx

from {{ ref('zd_tickets_field_history') }} as tfh
left join base as b
    on b.ticket_id = tfh.ticket_id
left join tc as tc
    on tc.ticket_id = tfh.ticket_id and tc.comment_sequence = 1
left join
  {{ ref('zd_tickets_escalations') }} as te
    on te.ticket_id = tfh.ticket_id
where tfh.updated > b.first_sent_to_norah
    and tc.created > b.first_sent_to_norah
group by tfh.ticket_id, tc.created