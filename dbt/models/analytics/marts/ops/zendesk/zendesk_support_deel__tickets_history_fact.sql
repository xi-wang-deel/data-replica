-- zendesk_support_deel__tickets_history_fact.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with first_escalated_at as (
    select
        ticket_id,
        first_escalated_at
    from
        {{ ref('int_zendesk_support_deel__tickets') }}
),

tickets_field_history as (
    select *
    from {{ ref('int_zendesk_support_deel__tickets_field_history_rf') }}
),

min_conversation as (
    select
        bc.ticket_id,
        min(bc.created) as created,
        count(distinct case
            when bc.created < fe.first_escalated_at
                then bc.user_id
        end) as number_of_distinct_assignees_commenting_before_first_escalated
    from
        {{ ref('int_zendesk_support_deel__tickets_base_conversation') }} as bc
        left join first_escalated_at as fe
            on bc.ticket_id = fe.ticket_id
    where bc.role = 'agent' and bc.is_public = true
    group by 1
),

final as (

    select

        -- IDs
        tfh.ticket_id,
        tc.number_of_distinct_assignees_commenting_before_first_escalated,
        -- Strings


        -- Numerics
        sum(case when tfh.field_name = 'assignee_id' and tfh.field_value_raw is not null then 1 else 0 end) as number_of_assignee_changes,
        count(distinct case when tfh.field_name = 'assignee_id' then tfh.field_value_raw end) as number_of_distinct_assignees,
        count(distinct case
            when
                tfh.field_name = 'assignee_id'
                and tfh.assigned_group_category in (
                    'L1 Support', 'L2 Support'
                )
                then tfh.field_value_raw
        end) as number_of_cx_distinct_assignees,
        count(distinct case when tfh.field_name = 'group_id' then tfh.field_value_raw end) as number_of_distinct_groups,
        count(distinct case
            when
                tfh.field_name = 'group_id'
                and tfh.assigned_group_category in (
                    'L1 Support', 'L2 Support'
                )
                then tfh.field_value_raw
        end) as number_of_cx_distinct_groups,
        sum(case
            when
                tfh.field_name = 'assignee_id' and tfh.field_value_raw is not null
                and tfh.field_updated_at < t.first_escalated_at
                then 1
            else 0
        end) as number_of_assignee_changes_before_first_escalated,
        count(distinct case
            when
                tfh.field_name = 'assignee_id'
                and tfh.field_updated_at < t.first_escalated_at
                then tfh.field_value_raw
        end) as number_of_distinct_assignees_before_first_escalated,
        count(distinct case
            when
                tfh.field_name = 'assignee_id'
                and tfh.assigned_group_category in (
                    'L1 Support', 'L2 Support'
                )
                and tfh.field_updated_at < t.first_escalated_at
                then tfh.field_value_raw
        end) as number_of_cx_distinct_assignees_before_first_escalated,
        count(distinct case
            when
                tfh.field_name = 'group_id'
                and tfh.field_updated_at < t.first_escalated_at
                then tfh.field_value_raw
        end) as number_of_distinct_groups_before_first_escalated,
        count(distinct case
            when
                tfh.field_name = 'group_id'
                and tfh.assigned_group_category in (
                    'L1 Support', 'L2 Support'
                )
                and tfh.field_updated_at < t.first_escalated_at
                then tfh.field_value_raw
        end) as number_of_cx_distinct_groups_before_first_escalated,


        -- Booleans


        -- Dates


        -- Timestamps
        coalesce(
            min(case when tfh.field_name = 'assignee_id' then tfh.field_updated_at end),
            tc.created,
            max(case when tfh.field_name = 'status' and tfh.field_value_raw = 'solved' then tfh.field_updated_at end)
        ) as chats_proxy_first_assigment,
        coalesce(
            min(tc.created),
            max(case when tfh.field_name = 'status' and tfh.field_value_raw = 'solved' then tfh.field_updated_at end),
            max(case when tfh.field_name = 'status' and tfh.field_value_raw = 'closed' then tfh.field_updated_at end)
        ) as first_response,
        min(
            case
                when
                    tfh.field_name = 'status'
                    and tfh.field_value_raw in ('hold', 'closed', 'solved')
                    and (tfh.updated_by_user_role = 'agent')
                    then tfh.field_updated_at
            end
        ) as first_updated_status,
        max(case when tfh.field_name = 'status' then tfh.field_updated_at end) as last_updated_status,
        max(case when tfh.field_name = 'assignee_id' then tfh.field_updated_at end) as last_updated_by_assignee,
        max(case when tfh.field_name = 'requester_id' then tfh.field_updated_at end) as last_updated_by_requester,
        greatest_ignore_nulls(
            max(case when tfh.field_name = 'status' and tfh.field_value_raw = 'solved' then tfh.field_updated_at end),
            max(case
                when
                    tfh.field_name = 'status'
                    and tfh.field_value_raw = 'closed'
                    and tfh.previous_field_value != 'solved'
                    then tfh.field_updated_at
            end)
        ) as solved,
        min(case when tfh.field_name = 'status' and tfh.field_value_raw = 'solved' then tfh.field_updated_at end) as first_solved,
        min(case when tfh.field_name = 'status' and tfh.field_value_raw in ('solved', 'closed') then tfh.field_updated_at end)
            as first_solved_or_closed,
        min(
            case
                when
                    tfh.field_name = 'status'
                    and tfh.field_value_raw = 'solved'
                    and (tfh.field_updated_at > te.escalated_to_ex_at or te.escalated_to_ex_at is null)
                    then tfh.field_updated_at
            end
        ) as first_solved_by_ex,
        max(
            case
                when tfh.field_name = 'status' and tfh.field_value_raw = 'closed'
                    then tfh.field_updated_at
            end
        ) as closed,
        min(
            case
                when tfh.field_name = 'status' and tfh.field_value_raw = 'closed' and tfh.field_updated_at > tc.created
                    then tfh.field_updated_at
            end
        ) as first_closed,
        min(
            case
                when
                    tfh.field_name = 'status'
                    and tfh.field_value_raw = 'closed'
                    and (tfh.field_updated_at > te.escalated_to_ex_at or te.escalated_to_ex_at is null)
                    then tfh.field_updated_at
            end
        ) as first_closed_by_ex,
        min(
            case
                when tfh.field_name = 'status' and tfh.field_value_raw = 'open' and tfh.field_updated_at > tc.created
                    then tfh.field_updated_at
            end
        ) as first_open,
        max(tfh.field_updated_at) as updated,
        min(case when tfh.field_name = 'assignee_id' then tfh.field_updated_at end) as initially_assigned,
        min(
            case
                when tfh.field_name = 'assignee_id' and (tfh.field_updated_at > te.escalated_to_ex_at or te.escalated_to_ex_at is null)
                    then tfh.field_updated_at
            end)
            as initially_assigned_to_ex

    -- Semi-structured data


    from
        tickets_field_history as tfh
        left join min_conversation as tc
            on tfh.ticket_id = tc.ticket_id
        left join {{ ref('int_zendesk_support_deel__tickets_escalations') }} as te
            on tfh.ticket_id = te.ticket_id
        left join first_escalated_at as t
            on tfh.ticket_id = t.ticket_id
    group by tfh.ticket_id, tc.number_of_distinct_assignees_commenting_before_first_escalated, tc.created--noqa: AM06
)

select *
from final
