--zendesk_support_deel__tickets_norah_history_fact.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with first_sent_to_norah as (
    select
        tfh.ticket_id,
        min(case when tfh.field_name = 'group_id' and tfh.value = '4758284541329' then tfh.updated end) as first_sent_to_norah
    from
        {{ ref('int_zendesk_support_deel__tickets_field_history') }} as tfh
    group by 1
),

ticket_comment as (
    select
        tc.ticket_id,
        tc.created,
        row_number() over (partition by tc.ticket_id order by tc.created asc) as comment_sequence
    from
        {{ ref('int_zendesk_support_deel__tickets_comments') }} as tc
        left join {{ ref('int_zendesk_support_deel__users') }} as zd_users
            on tc.user_id = zd_users.user_id
        left join first_sent_to_norah as b
            on tc.ticket_id = b.ticket_id
    where
        tc.is_public = 'TRUE' and tc.is_deel_agent = 'TRUE' and (tc.is_customer_support = 'TRUE' or tc.is_employee_experience = 'TRUE')  --and (zd_users.role = 'agent' or zd_users.role is null)
        and tc.user_id != 384005931138
        and tc.created > b.first_sent_to_norah
)

select
    tfh.ticket_id,
    min(b.first_sent_to_norah) as first_sent_to_norah,
    min(case when tfh.field_name = 'assignee_id' then tfh.updated end) as initially_assigned,
    coalesce(
        tc.created,
        max(case when tfh.field_name = 'status' and tfh.value = 'solved' then tfh.updated end),
        max(case when tfh.field_name = 'status' and tfh.value = 'closed' then tfh.updated end)
    ) as first_response,
    min(
        case
            when
                tfh.field_name = 'status'
                and tfh.value in ('hold', 'closed', 'solved')
                and (tfh.user_role = 'agent' or tfh.is_support_l1_group = 'Yes')
                then tfh.updated
        end
    ) as first_updated_status,
    min(case when tfh.field_name = 'status' and tfh.value = 'solved' then tfh.updated end) as first_solved,
    max(case when tfh.field_name = 'status' and tfh.value = 'solved' then tfh.updated end) as last_solved,
    min(case when tfh.field_name = 'status' and tfh.value = 'closed' and tfh.updated > tc.created then tfh.updated end) as first_closed,
    max(case when tfh.field_name = 'status' and tfh.value = 'closed' then tfh.updated end) as max_closed,
    min(case when tfh.field_name = 'status' and tfh.value in ('solved', 'closed') then tfh.updated end) as first_solved_or_closed,
    min(
        case
            when
                tfh.field_name = 'status'
                and tfh.value in ('solved', 'closed')
                and (tfh.updated > te.escalated_to_ex_at or te.escalated_to_ex_at is null)
                then tfh.updated
        end
    ) as first_solved_by_cx,
    max(
        case
            when
                tfh.field_name = 'status' and tfh.value in ('solved') and (tfh.updated > te.escalated_to_ex_at or te.escalated_to_ex_at is null)
                then tfh.updated
        end
    ) as last_solved_by_cx

from
    {{ ref('int_zendesk_support_deel__tickets_field_history') }} as tfh
    left join first_sent_to_norah as b
        on tfh.ticket_id = b.ticket_id
    left join ticket_comment as tc
        on tfh.ticket_id = tc.ticket_id and tc.comment_sequence = 1
    left join
        {{ ref('int_zendesk_support_deel__tickets_escalations') }} as te
        on tfh.ticket_id = te.ticket_id
where
    tfh.updated > b.first_sent_to_norah
    and tc.created > b.first_sent_to_norah
group by tfh.ticket_id, tc.created --noqa: AM06
