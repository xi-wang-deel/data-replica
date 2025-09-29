-- int_zendesk_support_deel__tickets_field_history_aggregated.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['zendesk_support']
) }}

with tickets_field_history as (
    select *
    from {{ ref('int_zendesk_support_deel__tickets_field_history_rf') }}
),

ticket_closed_timestamp as (
    select
        ticket_id,
        max(field_updated_at) as closed_at
    from
        tickets_field_history
    where
        field_name = 'status'
        and field_value_raw = 'closed'
    group by all
),

tickets_with_events_duration as (
    select
        tfh.*,
        timestampdiff('seconds', tfh.field_updated_at, coalesce(tfh.field_value_valid_to, c.closed_at, current_timestamp()))
            as event_duration_in_seconds
    from tickets_field_history as tfh
        left join ticket_closed_timestamp as c
            on tfh.ticket_id = c.ticket_id
),

ticket_features_still_active as (
    select
        ticket_id,
        max(iff(field_name = '1900004961013', field_value_raw, null)) as deel_advance_decision,
        max(iff(field_name = '1900004963053', field_value_raw, null)) as poa_decision,
        max(iff(field_name = 'EOR Quotes - Root Cause', field_value_raw, null)) as eor_quote_decision, -- is a custom_field, already joined in field_history
        max(iff(field_name = 'Product Area', field_value_raw, null)) as product_area,
        max(iff(field_name = 'What is your request or inquiry related to?', field_value_raw, null)) as request_type,
        max(iff(field_name = 'How easy/difficult was this to handle?', user_id, null)) as agent_filling_difficulty_user_id,
        max(iff(field_name = 'Agent Feedback', user_id, null)) as agent_filling_feedback_user_id,

        max(iff(
            field_name in (
                'Is there a relevant OpenDeel article?',
                'Is the relevant information available in Open Deel?',
                'Would you suggest adding it in Open Deel?'
            ),
            user_id, null
        )) as agent_filling_if_article_user_id,
        max(iff(field_name = 'Link to OpenDeel article used', user_id, null)) as agent_filling_article_link_user_id,
        max(iff(field_name = 'Was screen sharing used?', user_id, null)) as agent_filling_screensharing_user_id,
        max(iff(field_name = 'Incident Type', assigned_user_id, null)) as agent_assigned_atm_incident_raised_user_id,
        max(iff(field_name = 'Falcon reported', field_value_raw, null)) as falcon_reported,
        max(iff(field_name = 'Agent CSAT Score', assigned_group_category, null)) as csat_group_assigned_category,
        max(iff(field_name = 'Agent CSAT Score', assigned_user_id, null)) as csat_owner_agent_id,
        max(iff(field_name = 'Agent CSAT Score', field_updated_at, null)) as csat_created_at,
        max(iff(field_name = 'Agent CSAT Score', field_value, null)) as csat_score,
        max(iff(field_name = 'Agent CSAT Followup', field_value_raw, null)) as csat_agent_csat_followup,
        max(iff(field_name = 'CSAT Issue Type', field_value, null)) as csat_reason,
        max(iff(field_name = 'Negative CSAT', field_value, null)) as is_negative_csat
    from
        tickets_field_history
    where
        field_name in (
            -- below field names relate to Deel Decision on Root cause
            '1900004961013',
            '1900004963053',
            'EOR Quotes - Root Cause',
            'Product Area',
            'What is your request or inquiry related to?',
            -- below field names relate to "Agent feedback fields"
            'How easy/difficult was this to handle?',
            'Agent Feedback',
            'Is there a relevant OpenDeel article?',
            'Link to OpenDeel article used',
            'Was screen sharing used?',
            'Incident Type',
            'Falcon reported',
            -- below field names relate to Agent CSATs
            'Agent CSAT Score',
            'Agent CSAT Followup',
            'CSAT Issue Type',
            'Negative CSAT'
        )
        and field_value_raw != ''
        and is_update_active = true
    group by 1
),

group_positions as (
    select
        ticket_id,
        max(iff(field_sequence_order_asc = 1, field_value, null)) as first_group_ever,
        max(iff(field_sequence_order_asc = 1, field_value_raw, null)) as first_group_id_ever,
        max(iff(field_sequence_order_asc = 2, field_value, null)) as second_group_ever,
        max(iff(field_sequence_order_desc = 1, field_value, null)) as last_group_ever_base,
        case
            when last_group_ever_base like '%CSM%' then 'CSM'
            when last_group_ever_base like '%L2%' then 'L2 Support'
            else last_group_ever_base
        end as last_group_ever,
        max(iff(field_sequence_order_desc = 1, assigned_group_category, null)) as last_group_category_ever,
        max(iff(field_sequence_order_asc = 1, assigned_group_category, null)) as first_group_category_ever,
        max(iff(field_sequence_order_asc = 1, assigned_group_subcategory, null)) as first_group_subcategory_ever
    from
        tickets_field_history
    where field_name = 'group_id'
    group by 1
),

agent_total_time as (
    select
        ticket_id,
        assigned_user_id,
        sum(case when field_name = 'assignee_id' and field_value_raw is not null then event_duration_in_seconds else 0 end)
            as total_agent_assign_time_seconds,
        sum(case
            when field_name = 'status' and field_value_raw = 'open'
                then event_duration_in_seconds
            else 0
        end) as total_agent_open_time_seconds
    from tickets_with_events_duration
    group by 1, 2
),

status_and_assignee_history as (

    select

        -- IDs
        tfh.ticket_id,
        max_by(a.assigned_user_id, a.total_agent_assign_time_seconds) as top_agent_by_assigned_time_id,
        max_by(a.assigned_user_id, a.total_agent_open_time_seconds) as top_agent_by_open_time_id,
        -- Strings
        min_by(tfh.updated_by_user_name, case when tfh.field_value_raw = 'solved' then tfh.field_updated_at end) as first_solver_name,
        min_by(tfh.field_value, case when tfh.field_name_raw = 'ticket_form_id' then tfh.field_updated_at end) as first_ever_form_name,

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

        min(
            case
                when
                    tfh.field_name = 'status'
                    and tfh.field_value_raw in ('hold', 'closed', 'solved')
                    and (tfh.updated_by_user_role = 'agent')
                    then tfh.field_updated_at
            end
        ) as first_updated_status_at,
        max(case when tfh.field_name = 'status' then tfh.field_updated_at end) as last_updated_status_at,
        max(case when tfh.field_name = 'assignee_id' then tfh.field_updated_at end) as last_updated_by_assignee_at,
        max(case when tfh.field_name = 'requester_id' then tfh.field_updated_at end) as last_updated_by_requester_at,
        greatest_ignore_nulls(
            max(case when tfh.field_name = 'status' and tfh.field_value_raw = 'solved' then tfh.field_updated_at end),
            max(case
                when
                    tfh.field_name = 'status'
                    and tfh.field_value_raw = 'closed'
                    and tfh.previous_field_value != 'solved'
                    then tfh.field_updated_at
            end)
        ) as solved_at,
        min(case when tfh.field_name = 'status' and tfh.field_value_raw = 'solved' then tfh.field_updated_at end) as first_solved,
        min(case when tfh.field_name = 'status' and tfh.field_value_raw in ('solved', 'closed') then tfh.field_updated_at end)
            as first_solved_or_closed_at,
        max(
            case
                when tfh.field_name = 'status' and tfh.field_value_raw = 'closed'
                    then tfh.field_updated_at
            end
        ) as closed_at,
        min(
            case
                when tfh.field_name = 'status' and tfh.field_value_raw = 'closed' --and field_updated_at > tc.created
                    then tfh.field_updated_at
            end
        ) as first_closed_at,
        min(
            case
                when tfh.field_name = 'status' and tfh.field_value_raw = 'open' --and field_updated_at > tc.created
                    then tfh.field_updated_at
            end
        ) as first_open_at,
        min(case when tfh.field_name = 'assignee_id' then tfh.field_updated_at end) as first_assigned_at,

        --Fintech custom Status duration
        sum(
            case
                when tfh.field_name_raw = '36827039686161' and tfh.field_value_raw = 1
                    then tfh.event_duration_in_seconds
                else 0
            end
        ) as duration_ft_pending_fintech_support,

        sum(
            case
                when tfh.field_name_raw = '36827001842449' and tfh.field_value_raw = 1
                    then tfh.event_duration_in_seconds
                else 0
            end
        ) as duration_ft_pending_internal_escalations,

        sum(
            case
                when tfh.field_name_raw = '36827000208145' and tfh.field_value_raw = 1
                    then tfh.event_duration_in_seconds
                else 0
            end
        ) as duration_ft_pending_psp

    from
        tickets_with_events_duration as tfh
        left join agent_total_time as a
            on tfh.ticket_id = a.ticket_id
    group by 1
),

first_deel_ai_conversation_value as (
    select
        ticket_id,
        min_by(field_value_raw, field_updated_at) as first_deel_ai_conversation_id
    from tickets_field_history
    where field_name = 'Deel AI Conversation ID' and field_value_raw != ''
    group by all
),

tickets as (
    select distinct ticket_id
    from tickets_field_history
),

final as (
    select
        --IDs
        t.ticket_id,
        groups.first_group_id_ever,
        coalesce(
            still_active.agent_filling_difficulty_user_id,
            still_active.agent_filling_feedback_user_id,
            still_active.agent_filling_if_article_user_id,
            still_active.agent_filling_article_link_user_id,
            still_active.agent_filling_screensharing_user_id
        ) as feedback_agent_id,
        still_active.agent_assigned_atm_incident_raised_user_id,
        still_active.csat_owner_agent_id,
        status_assignee.top_agent_by_assigned_time_id,
        status_assignee.top_agent_by_open_time_id,
        try_to_number(deel_ai.first_deel_ai_conversation_id) as first_deel_ai_conversation_id,

        -- Strings
        status_assignee.first_solver_name,
        status_assignee.first_ever_form_name,
        groups.first_group_ever,
        groups.second_group_ever,
        groups.last_group_ever,
        groups.last_group_category_ever,
        groups.first_group_category_ever,
        groups.first_group_subcategory_ever,
        still_active.deel_advance_decision,
        still_active.poa_decision,
        still_active.eor_quote_decision,
        still_active.product_area,
        still_active.request_type,
        still_active.csat_group_assigned_category,
        still_active.csat_agent_csat_followup,
        still_active.csat_reason,
        still_active.is_negative_csat,

        -- Numerics
        status_assignee.number_of_assignee_changes,
        status_assignee.number_of_distinct_assignees,
        status_assignee.number_of_cx_distinct_assignees,
        status_assignee.number_of_distinct_groups,
        status_assignee.number_of_cx_distinct_groups,
        status_assignee.duration_ft_pending_fintech_support,
        status_assignee.duration_ft_pending_internal_escalations,
        status_assignee.duration_ft_pending_psp,
        still_active.falcon_reported,
        still_active.csat_score,

        -- Timestamps
        still_active.csat_created_at,
        status_assignee.first_updated_status_at,
        status_assignee.last_updated_status_at,
        status_assignee.last_updated_by_assignee_at,
        status_assignee.last_updated_by_requester_at,
        status_assignee.solved_at,
        status_assignee.first_solved_or_closed_at,
        status_assignee.closed_at,
        status_assignee.first_closed_at,
        status_assignee.first_open_at,
        status_assignee.first_assigned_at


    from
        tickets as t

        left join status_and_assignee_history as status_assignee
            on t.ticket_id = status_assignee.ticket_id

        left join group_positions as groups
            on t.ticket_id = groups.ticket_id

        left join ticket_features_still_active as still_active
            on t.ticket_id = still_active.ticket_id

        left join first_deel_ai_conversation_value as deel_ai
            on t.ticket_id = deel_ai.ticket_id
)

select *
from final
