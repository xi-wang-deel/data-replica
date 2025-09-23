-- int_support_case_events.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['hourly']
) }}

with int_events_history as (
    select *
    from {{ ref('int_zendesk_support_deel__events_history') }}
    where event_category != 'handling' -- we don't need handling events for support case events
),

int_tickets as (
    select
        ticket_id,
        created_at,
        solved_at
    from {{ ref('int_zendesk_support_deel__tickets') }}
),

int_support_cases as (
    select *
    from {{ ref('int_zendesk_support_deel__support_cases') }}
    where
        distinct_issues_involved = 0 -- for now, we are filtering only for simple cases and will expand to more difficult cases soon
        and distinct_wb_tasks_involved = 0
        and distinct_tickets_involved <= 2 -- filter for cases only with 1 escalation
        and distinct_gainsight_ctas_involved = 0
        and created_at > '2023-12-31' -- filter for support cases created more recently as older ones have different logic
),

movements as (
/*
    CTE to get the movement events
    this is needed in the next CTE to flag events that occur between the start and end of each movement
    */
    select distinct
        e.event_starting_value_raw as original_ticket_id,
        e.event_ending_value_raw as linked_ticket_id,
        e.event_started_at as moved_at,
        e.event_duration_ended_at as movement_ended_at,
        e.is_duplicate_movement,
        case
            -- for all non duplicated events, set this to 1
            when not e.is_duplicate_movement
                then 1
            -- for all duplicated events, we rank by the event that lasted the longest
            else row_number() over (partition by e.root_ticket_id, e.movement_duplication_group order by e.event_duration_in_seconds desc)
        end as duplication_rank,
        linked.solved_at as linked_solved_at
    from int_events_history as e
        left join int_tickets as linked
            on e.event_ending_value_raw::string = linked.ticket_id::string
    where
        e.is_movement_event_category
    qualify (row_number() over (partition by linked_ticket_id order by movement_ended_at desc)) = 1
),

flag_events_after_escalation as (
    select
        e.*,
        coalesce(linked_events.duplication_rank, m.duplication_rank) as duplication_rank_coalesce,
        coalesce(e.is_duplicate_movement, linked_events.is_duplicate_movement) as is_duplication,
        iff(is_duplication is null, 1, duplication_rank_coalesce) as duplication_rank_no_nulls,
        m.linked_solved_at,
        root.solved_at as root_solved_at,
        max(case when e.event_category != 'original' then m.linked_solved_at end) over (partition by e.root_ticket_id) as max_linked_solved_at,
        (
            linked_events.linked_ticket_id is not null -- event is between 'movement timeframe' of linked ticket
            or coalesce(e.event_started_at >= max_linked_solved_at and e.event_started_at < coalesce(root.solved_at, '9099-12-31'), false) -- events are between the time the last linked ticket was solved, and the root ticket was solved
            or e.event_started_at < root.created_at -- events are before the root ticket was created (AI and agent chat)
            or e.is_movement_event_category = true -- all movement events
        ) and duplication_rank_no_nulls = 1 as is_support_case_event
    from int_events_history as e

        -- this joins the movement event that is active during each event
        left join movements as linked_events
            on
                e.ticket_id::string = linked_events.linked_ticket_id::string
                and e.event_started_at >= linked_events.moved_at
                and e.event_started_at < linked_events.movement_ended_at

        left join int_tickets as root
            on e.root_ticket_id = root.ticket_id

        -- this joins the movement details calculated in the previous CTE
        left join movements as m
            on
                e.event_ending_value_raw::string = m.linked_ticket_id::string
                and e.event_started_at = m.moved_at
),

final as (
    select

        -- Primary key
        events.event_history_unique_id,

        -- IDs
        events.root_ticket_id,
        events.ticket_id,

        -- Strings
        events.event_starting_value_raw,
        events.event_ending_value_raw,
        events.event_starting_value_name,
        events.event_ending_value_name,
        events.event_starting_name,
        events.event_ending_name,
        events.event_category,
        events.event_category_type,

        -- Timestamps
        events.event_started_at,
        coalesce(
            case
                -- for agent, group and assignee changes, we take the first timestamp for either when this ticket was solved, or when the assignee changed on the next ticket
                -- this is because we want to capture the time when there is no one assigned to the case (ie. the previous ticket is solved before an agent is assigned to the next ticket)
                -- and when the assignee changes on the next ticket, before the previous ticket is solved
                when events.event_category_type in ('assign', 'group', 'status')
                    then least_ignore_nulls(
                        events.event_duration_ended_at,
                        lead(events.event_started_at)
                            over (
                                partition by events.root_ticket_id, events.event_category_type, events.is_support_case_event
                                order by events.event_started_at
                            )
                    )
                -- for other events we just keep the standard timestamp
                else events.event_duration_ended_at
            end,
            cases.solved_at, -- if the event didn't end, we set it to the solved timestamp of the support case (although it should always end
            current_timestamp
        ) as event_ended_at,
        cases.solved_at as support_case_closed_at,
        events.linked_solved_at,
        events.max_linked_solved_at,
        events.root_solved_at,

        -- Numerics

        events.duplication_rank_no_nulls as duplication_rank,
        events.movement_chain_depth,

        -- Booleans
        events.is_movement_event_category,
        events.is_support_case_event,
        events.is_duplication

    from flag_events_after_escalation as events

        inner join int_support_cases as cases
            on events.root_ticket_id = cases.root_ticket_id
)

select *
from final
