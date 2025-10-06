-- int_support_case_components.sql

{{
  config(
    materialized = 'table',
    schema = 'ops',
    tags = ['hourly']
  )
}}

with int_time_slices as (
    select *
    from {{ ref('int_support_case_time_slices') }}
),

int_support_case_events as (
    select *
    from {{ ref('int_support_case_events') }}
    where
        is_support_case_event
        and duplication_rank = 1
),

assign_events as (
    select
        root_ticket_id,
        ticket_id,
        event_started_at,
        event_ended_at,
        event_starting_value_raw as agent_user_id
    from int_support_case_events
    where event_category_type in ('assign')
),

status_events as (
    select
        root_ticket_id,
        ticket_id,
        event_started_at,
        event_ended_at,
        event_starting_value_raw as event
    from int_support_case_events
    where event_category = 'status' and event_starting_value_raw not in ('new', 'deleted')
),

group_events as (
    select
        root_ticket_id,
        ticket_id,
        event_started_at,
        event_ended_at,
        event_starting_value_raw as group_id
    from int_support_case_events
    where event_category = 'group'
),

ai_chat_events as (
    select
        root_ticket_id,
        ticket_id,
        event_started_at,
        event_ended_at,
        'ai_chat' as event
    from int_support_case_events
    where event_category = 'ai_chat'
),

time_to_assign_events as (
    select
        root_ticket_id,
        ticket_id,
        event_started_at,
        event_ended_at,
        'time_to_assign' as event
    from int_support_case_events
    where
        (event_category = 'initial_state' and event_ending_name = 'assign')
),

agent_active_events as (
    select
        root_ticket_id,
        ticket_id,
        event_started_at,
        event_ended_at,
        'agent_active' as event
    from int_support_case_events
    where event_category = 'time_on_ticket'
),

chat_session_events as (
    select
        root_ticket_id,
        ticket_id,
        event_started_at,
        event_ended_at,
        'agent_chat' as event
    from int_support_case_events
    where event_category = 'agent_chat'
),

movement_events as (
    select
        root_ticket_id,
        ticket_id as active_ticket_id,
        event_started_at,
        event_ended_at,
        event_ending_value_name as escalation_group,
        event_ending_name as escalation_level,
        movement_chain_depth as escalation_chain_depth
    from int_support_case_events
    where is_movement_event_category
),

events_with_change_flag as (
    select distinct
    -- TIME TO ASSIGN FOR ESCALATED TICKETS
        ti.root_ticket_id,
        ti.start_at,
        ti.end_at,

        -- join agent
        ae.agent_user_id as agent_user_id_base,

        -- join group
        ge.group_id as group_id_base,

        -- derive event
        coalesce(
            ai.event,
            ce.event,
            tta.event,
            nullif(se.event, 'open'), -- if the status is not open, then we take the status event before the agent active event
            aoe.event,
            se.event
        ) as event_base,

        -- escalation
        m.escalation_group,
        m.escalation_level,
        m.escalation_chain_depth,
        m.active_ticket_id,

        {{ dbt_utils.generate_surrogate_key([
            'agent_user_id_base',
            'group_id_base',
            'event_base',
            'escalation_group',
            'escalation_level',
            'escalation_chain_depth',
            'active_ticket_id'
        ]) }} as component_combination_key --noqa -- a key to identify when this combination of components changes

    from int_time_slices as ti
        left join assign_events as ae
            on
                ti.root_ticket_id = ae.root_ticket_id
                and ti.start_at >= ae.event_started_at
                and ti.start_at < ae.event_ended_at

        left join group_events as ge
            on
                ti.root_ticket_id = ge.root_ticket_id
                and ti.start_at >= ge.event_started_at
                and ti.start_at < ge.event_ended_at

        left join status_events as se
            on
                ti.root_ticket_id = se.root_ticket_id
                and ti.start_at >= se.event_started_at
                and ti.start_at < se.event_ended_at

        left join chat_session_events as ce
            on
                ti.root_ticket_id = ce.root_ticket_id
                and ti.start_at >= ce.event_started_at
                and ti.start_at < ce.event_ended_at

        left join agent_active_events as aoe
            on
                ti.root_ticket_id = aoe.root_ticket_id
                and ti.start_at >= aoe.event_started_at
                and ti.start_at < aoe.event_ended_at

        left join time_to_assign_events as tta
            on
                ti.root_ticket_id = tta.root_ticket_id
                and ti.start_at >= tta.event_started_at
                and ti.start_at < tta.event_ended_at

        left join ai_chat_events as ai
            on
                ti.root_ticket_id = ai.root_ticket_id
                and ti.start_at >= ai.event_started_at
                and ti.start_at < ai.event_ended_at

        left join movement_events as m
            on
                ti.root_ticket_id = m.root_ticket_id
                and ti.start_at >= m.event_started_at
                and ti.start_at < m.event_ended_at

    where
        ti.start_at < ti.support_case_closed_at
),

events_with_session_split as (
    select
        *,
        conditional_change_event(component_combination_key) over (partition by root_ticket_id order by start_at) as change_event
    from events_with_change_flag
),

collapsed_events as (
    select
        e.root_ticket_id,
        e.change_event,
        e.component_combination_key,
        min(e.start_at) as start_at_agg,
        max(e.end_at) as end_at_agg,
        datediff('second', start_at_agg, end_at_agg) as duration_seconds,
        e.agent_user_id_base as agent_user_id,
        e.group_id_base as group_id,
        e.event_base as event,
        e.escalation_group,
        e.escalation_level,
        e.escalation_chain_depth,
        e.active_ticket_id

    from
        events_with_session_split as e

    group by all
),

final as (
    select
        -- IDs
        root_ticket_id,
        component_combination_key,
        {{ dbt_utils.generate_surrogate_key(['root_ticket_id', 'start_at_agg']) }} as unique_key,
        agent_user_id,
        group_id,
        active_ticket_id,

        -- Strings
        event,
        escalation_group,
        escalation_level,
        escalation_chain_depth,

        -- Timestamps
        start_at_agg as start_at,
        end_at_agg as end_at,

        -- Numerics
        duration_seconds

    from collapsed_events
    where
        component_combination_key != 'eb66153e09d138b38fc979bff5b437d5' -- remove events with all null
        and duration_seconds > 0 -- remove events with 0 duration
)

select *
from final
