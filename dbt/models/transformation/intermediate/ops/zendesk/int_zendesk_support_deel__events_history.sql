-- int_zendesk_support_deel__events_history.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['zendesk_support']
) }}

-- Returns the list sorted alphabetically
{% set movement_event_categories = dbt_utils.get_column_values(
        table=ref('int_zendesk_support_deel__ticket_movements'),
        column='movement_type'
    )
%}

-- surface only certain events to marts
{% set surface_in_marts =
    (
        'assign',
        'unassign',
        'group',
        'no_group',
        'status',
        'handling',
        'escalation',
        'deescalation',
        'transfer',
        'follow_up'
    )
%}

with ticket_field_history_base as (
    select *
    from {{ ref('int_zendesk_support_deel__tickets_field_history_rf') }}
),

ticket_field_history_key_fields as (
    select *
    from ticket_field_history_base

    where
        field_name in ('status', 'assignee_id', 'group_id')
),

base_conversation as (
    select *
    from {{ ref('int_zendesk_support_deel__tickets_base_conversation') }}
    where is_public = true
),

tags_history as (
    select *
    from {{ ref('stg_zendesk_support_deel__tickets_tag_history') }}
    where tag in ('agent_ooo', 'ai-thank-you')
),

ticket_movements as (
    select *
    from {{ ref('int_zendesk_support_deel__ticket_movements') }}
),

deel_ai_chats as ( -- bringing DEEL AI chats in so that we can see which tickets were initiated from AI support
    select *
    from {{ ref('int_deel_ai_chat_support_conversations') }}
    where first_ticket_id is not null -- get chats that were successfully escalated to ZD
),

base_tickets as ( -- get the created date of the ticket
    select *
    from {{ ref('base_zendesk_support_deel__tickets') }}
),

chat_sessions as (
    select
        c.ticket_id,
        t.created_at,
        c.chat_id,
        min(c.created) as chat_started_at,
        greatest_ignore_nulls(max(c.created), t.created_at) as chat_ended_at, -- for chats created before the ticket, cover the gap between chats ending a few seconds before ticket creation
        max(case when c.role = 'agent' then c.user_id end) as agent_user_id,
        max(case when c.role = 'agent' then c.user_name end) as agent_user_name
    from base_conversation as c
    left join base_tickets as t
        on c.ticket_id = t.ticket_id
    group by all
),

root_ticket_mapping as (
    select distinct
        root_ticket_id,
        linked_ticket_id as ticket_id
    from ticket_movements
),

ticket_closed_timestamp as (
    select
        history.ticket_id,
        max(case when t.status in ('solved', 'closed') then history.field_updated_at end) as closed_at
    from
        ticket_field_history_key_fields as history
        left join base_tickets as t -- get current status
            on history.ticket_id = t.ticket_id
    where
        history.field_name = 'status'
        and history.field_value_raw = 'closed'
    group by all
),

tickets_field_history_window_functions as (
    /*
    This CTE calculates some window functions that are needed for both event types below to avoid repeating them
    */
    select
        *,
        count(iff(field_value = 'open', field_value, null))
            over (partition by ticket_id order by field_updated_at rows between unbounded preceding and current row)
            as count_open_ticket

    from
        ticket_field_history_key_fields
),

ticket_field_events as (
    select
        --IDs
        ticket_id,
        tickets_field_history_unique_id,
        user_id as author_user_id,
        assigned_user_id as event_assigned_agent_id,
        assigned_group_id as event_assigned_group_id,

        -- Strings
        case
            when field_name = 'assignee_id' and field_value_raw is not null then 'assign'
            when field_name = 'assignee_id' and field_value_raw is null then 'unassign'
            when field_name = 'group_id' and field_value_raw is not null then 'group'
            when field_name = 'group_id' and field_value_raw is null then 'no_group'
            else field_name
        end as event_category,
        event_category as event_starting_name,
        iff(is_update_active = true, null, event_category) as event_ending_name,
        case
            when field_value = 'open' and count_open_ticket > 1 and previous_field_value in ('hold', 'solved', 'pending')
                then 'reopened'
            when field_value = 'open' and count_open_ticket = 1
                then 'first_opened'
            -- sometimes tickets are moved straight to closed, instead of via solved, but these should still be counted as solved
            when field_value = 'closed' and previous_field_value in ('open', 'pending')
                then 'solved'
            else field_value
        end as event_starting_value_name,
        lead(event_starting_value_name) over (partition by ticket_id, field_name order by field_updated_at) as event_ending_value_name,
        field_value_raw as event_starting_value_raw,
        lead(field_value_raw) over (partition by ticket_id, field_name order by field_updated_at) as event_ending_value_raw,
        updated_by_user_name as author_name,
        updated_by_user_role as author_role,
        assigned_group_name as event_assigned_group,
        assigned_group_category as event_assigned_group_category,
        assigned_group_subcategory as event_assigned_group_subcategory,
        assigned_user_name as event_assigned_agent_name,
        ticket_status as event_status,
        previous_field_value,
        null as movement_event_subcategory,
        null as movement_event_moved_from_tool,
        null as movement_event_moved_to_tool,

        -- Numerics
        field_sequence_order_asc as event_category_activity_rank_asc_base,
        field_sequence_order_desc as event_category_activity_rank_desc_base,
        null as movement_chain_depth,

        -- Timestamps
        field_updated_at as event_started_at,
        lead(event_started_at) over (partition by ticket_id, field_name order by event_started_at) as event_ended_at,
        null as movement_event_solved_at,

        -- Booleans
        is_updated_by_automation_user as is_automation_author,
        null as is_escalation_declined,
        null as is_duplicate_movement,
        null as movement_duplication_group

    from tickets_field_history_window_functions

    where
        field_name in ('status', 'assignee_id', 'group_id')
),

initial_field_events as ( -- this CTE creates events to track how long it took for certain fields to be filled for the first time
    select
        --IDs
        history.ticket_id,
        history.tickets_field_history_unique_id,
        null as author_user_id,
        null as event_assigned_agent_id,
        null as event_assigned_group_id,

        -- Strings
        'initial_state' as event_category,
        null as event_starting_name,
        history.event_category as event_ending_name,
        null as event_starting_value_name,
        history.event_starting_value_name as event_ending_value_name,
        null as event_starting_value_raw,
        history.event_starting_value_raw as event_ending_value_raw,
        null as author_name,
        null as author_role,
        null as event_assigned_group,
        null as event_assigned_group_category,
        null as event_assigned_group_subcategory,
        null as event_assigned_agent_name,
        null as event_status,
        null,
        null as movement_event_subcategory,
        null as movement_event_moved_from_tool,
        null as movement_event_moved_to_tool,

        -- Numerics
        0 as event_category_activity_rank_asc_base,
        0 as event_category_activity_rank_desc_base,
        null as movement_chain_depth,

        -- Timestamps
        tickets.created_at as event_started_at,
        history.event_started_at as event_ended_at,
        null as movement_event_solved_at,

        -- Booleans
        null as is_automation_author,
        null as is_escalation_declined,
        null as is_duplicate_movement,
        null as movement_duplication_group

    from ticket_field_events as history
    left join base_tickets as tickets
        on history.ticket_id = tickets.ticket_id

    where event_category_activity_rank_asc_base = 1
),

time_on_ticket_events as (
    select
        --IDs
        ticket_id,
        tickets_field_history_unique_id,
        user_id as author_user_id,
        assigned_user_id as event_assigned_agent_id,
        assigned_group_id as event_assigned_group_id,

        -- Strings
        'time_on_ticket' as event_category,
        'agent_active' as event_starting_name,
        'agent_unactive' as event_ending_name,
        assigned_user_name as event_starting_value_name,
        assigned_user_name as event_ending_value_name,
        assigned_user_id as event_starting_value_raw,
        assigned_user_id as event_ending_value_raw,
        updated_by_user_name as author_name,
        updated_by_user_role as author_role,
        assigned_group_name as event_assigned_group,
        assigned_group_category as event_assigned_group_category,
        assigned_group_subcategory as event_assigned_group_subcategory,
        assigned_user_name as event_assigned_agent_name,
        ticket_status as event_status,
        null as previous_field_value,
        null as movement_event_subcategory,
        null as movement_event_moved_from_tool,
        null as movement_event_moved_to_tool,

        -- Numerics
        field_sequence_order_asc as event_category_activity_rank_asc_base,
        field_sequence_order_desc as event_category_activity_rank_desc_base,
        null as movement_chain_depth,

        -- Timestamps
        dateadd(second, -(field_value)::numeric, field_updated_at) as event_started_at,
        field_updated_at as event_ended_at,
        null as movement_event_solved_at,

        -- Booleans
        is_updated_by_automation_user as is_automation_author,
        null as is_escalation_declined,
        null as is_duplicate_movement,
        null as movement_duplication_group

    from ticket_field_history_base

    where
        field_name in ('Time spent last update (sec)')
        and field_value_raw != ''
),

/*
 The CTE below creates "custom events" - at the moment, these are just "handlings".
 A handling is a combination of status changes and assignee changes, and therefore uses different timestamps to signal the "end" of the event
 (eg. a status event ends when the status next changes, however a handling event can end either when the status changes, or when the assignee changes)
 The key differences between this CTE and the one above is the "next event value" and "event ended at" calculation (partitioning by just ticket id instead of event category as well)
 */
custom_events as (
    select
        --IDs
        ticket_id,
        tickets_field_history_unique_id,
        author_user_id,
        event_assigned_agent_id,
        event_assigned_group_id,

        -- Strings
        'handling' as event_category,
        event_starting_name,
        lead(event_starting_name) over (partition by ticket_id order by event_started_at) as event_ending_name,
        event_starting_value_name,
        lead(event_starting_value_name) over (partition by ticket_id order by event_started_at) as event_ending_value_name,
        event_starting_value_raw,
        lead(event_starting_value_raw) over (partition by ticket_id order by event_started_at) as event_ending_value_raw,
        author_name,
        author_role,
        event_assigned_group,
        event_assigned_group_category,
        event_assigned_group_subcategory,
        event_assigned_agent_name,
        event_status,
        previous_field_value,
        movement_event_subcategory,
        movement_event_moved_from_tool,
        movement_event_moved_to_tool,

        -- Numerics
        null as event_category_activity_rank_asc_base, -- setting these to null to be calculated later. Don't want to recalculate all category types order as its performance expensive
        null as event_category_activity_rank_desc_base,
        null as movement_chain_depth,

        -- Timestamps
        event_started_at,
        lead(event_started_at) over (partition by ticket_id order by event_started_at) as event_ended_at,
        movement_event_solved_at,

        -- Booleans
        is_automation_author,
        null as is_escalation_declined,
        null as is_duplicate_movement,
        null as movement_duplication_group

    from ticket_field_events
    where
        event_category in ('status', 'assign')
),

movement_events as (
    select
        --IDs
        movement.root_ticket_id as ticket_id,
        null as tickets_field_history_unique_id,
        movement.movement_author_id as author_user_id,
        field_history.assigned_user_id as event_assigned_agent_id,
        field_history.assigned_group_id as event_assigned_group_id,

        -- Strings
        movement.movement_type as event_category,
        movement.moved_from_level as event_starting_name,
        movement.moved_to_level as event_ending_name,
        movement.moved_from_group as event_starting_value_name,
        movement.moved_to_group as event_ending_value_name,
        coalesce(
            movement.original_ticket_id::string,
            movement.original_issue_key::string,
            movement.original_gainsight_cta_id::string
        ) as event_starting_value_raw,
        coalesce(
            movement.linked_ticket_id::string,
            movement.linked_issue_key::string,
            movement.linked_wb_task_id::string,
            movement.linked_gainsight_cta_id::string
        ) as event_ending_value_raw,
        movement.movement_author_name as author_name,
        movement.movement_author_role as author_role,
        field_history.assigned_group_name as event_assigned_group,
        field_history.assigned_group_category as event_assigned_group_category,
        field_history.assigned_group_subcategory as event_assigned_group_subcategory,
        field_history.assigned_user_name as event_assigned_agent_name,
        field_history.ticket_status as event_status,
        null as previous_field_value,
        movement.movement_reason as movement_event_subcategory,
        movement.moved_from_tool as movement_event_moved_from_tool,
        movement.moved_to_tool as movement_event_moved_to_tool,

        -- Numerics
        movement.movement_order_asc as event_category_activity_rank_asc_base,
        movement.movement_order_desc as event_category_activity_rank_desc_base,
        movement.chain_depth as movement_chain_depth,

        -- Timestamps
        movement.moved_at as event_started_at,
        movement.movement_ended_at as event_ended_at,
        movement.linked_movement_solved_at as movement_event_solved_at,

        -- Booleans
        null as is_automation_author,
        movement.is_escalation_declined,
        movement.is_duplicate as is_duplicate_movement,
        movement.duplication_group as movement_duplication_group

    from
        ticket_movements as movement

        left join ticket_field_history_key_fields as field_history
            on
                movement.original_ticket_id = field_history.ticket_id -- display the assigned user and group data of the original ticket instead of the root as this is more relevant
                and movement.moved_at > field_history.field_updated_at

    qualify row_number() over (partition by movement.unique_key order by field_history.field_updated_at desc) = 1
),

agent_chat_events as (
    select
        --IDs
        chat.ticket_id,
        null as tickets_field_history_unique_id,
        chat.agent_user_id as author_user_id,
        field_history.assigned_user_id as event_assigned_agent_id,
        field_history.assigned_group_id as event_assigned_group_id,

        -- Strings
        'agent_chat' as event_category,
        'agent_chat' as event_starting_name,
        'agent_chat' as event_ending_name,
        'created' as event_starting_value_name,
        'ended' as event_ending_value_name,
        chat_id as event_starting_value_raw,
        chat_id as event_ending_value_raw,
        chat.agent_user_name as author_name,
        'agent' as author_role,
        field_history.assigned_group_name as event_assigned_group,
        field_history.assigned_group_category as event_assigned_group_category,
        field_history.assigned_group_subcategory as event_assigned_group_subcategory,
        field_history.assigned_user_name as event_assigned_agent_name,
        field_history.ticket_status as event_status,
        null as previous_field_value,
        null as movement_event_subcategory,
        null as movement_event_moved_from_tool,
        null as movement_event_moved_to_tool,

        -- Numerics
        null as event_category_activity_rank_asc_base,
        null as event_category_activity_rank_desc_base,
        null as movement_chain_depth,

        -- Timestamps
        chat.chat_started_at as event_started_at,
        chat.chat_ended_at as event_ended_at,
        null as movement_event_solved_at,

        -- Booleans
        null as is_automation_author,
        null as is_escalation_declined,
        null as is_duplicate_movement,
        null as movement_duplication_group

    from
        chat_sessions as chat

        left join ticket_field_history_key_fields as field_history
            on
                chat.ticket_id = field_history.ticket_id -- display the assigned user and group data of the original ticket instead of the root as this is more relevant
                and chat.chat_started_at > field_history.field_updated_at

    where chat.ticket_id is not null

    qualify row_number() over (partition by chat.chat_id order by field_history.field_updated_at desc) = 1
),

deel_ai_chat_events as (
    select
        --IDs
        first_ticket_id as ticket_id,
        null as tickets_field_history_unique_id,
        null as author_user_id,
        null as event_assigned_agent_id,
        null as event_assigned_group_id,

        -- Strings
        'ai_chat' as event_category,
        'ai_chat' as event_starting_name,
        'ai_chat' as event_ending_name,
        'created' as event_starting_value_name,
        'escalated' as event_ending_value_name,
        conversation_id::string as event_starting_value_raw,
        first_ticket_id::string as event_ending_value_raw,
        null as author_name,
        null as author_role,
        null as event_assigned_group,
        null as event_assigned_group_category,
        null as event_assigned_group_subcategory,
        null as event_assigned_agent_name,
        null as event_status,
        null as previous_field_value,
        null as movement_event_subcategory,
        'deel_ai' as movement_event_moved_from_tool,
        'zendesk' as movement_event_moved_to_tool,

        -- Numerics
        1 as event_category_activity_rank_asc_base,
        1 as event_category_activity_rank_desc_base,
        null as movement_chain_depth,

        -- Timestamps
        conversation_initiated_at as event_started_at,
        first_ticket_created_at as event_ended_at,
        null as movement_event_solved_at,

        -- Booleans
        null as is_automation_author,
        null as is_escalation_declined,
        null as is_duplicate_movement,
        null as movement_duplication_group

    from
        deel_ai_chats
),

merged_events as (
    select *
    from ticket_field_events
    union all
    select *
    from custom_events
    -- filter out events that are in a waiting status as these do not count as handlings
    where event_status not in ('new', 'pending', 'hold', 'solved', 'closed')
    union all
    select *
    from movement_events
    union all
    select *
    from deel_ai_chat_events
    union all
    select *
    from initial_field_events
    union all
    select *
    from time_on_ticket_events
    union all
    select *
    from agent_chat_events
),

ranked_activity as (
    select
        *,
        coalesce( -- using coalesce here to get precalculated values, only handling event should need it calculated again
            event_category_activity_rank_asc_base,
            row_number()
                over (partition by ticket_id, event_category order by event_started_at, event_ended_at)
        ) as event_category_activity_rank_asc,
        coalesce(
            event_category_activity_rank_desc_base,
            row_number()
                over (partition by ticket_id, event_category order by event_started_at desc, event_ended_at desc)
        ) as event_category_activity_rank_desc,
        row_number()
            over (partition by ticket_id, event_category, event_starting_value_name order by event_started_at, event_ended_at)
            as event_starting_value_activity_rank_asc,
        row_number()
            over (partition by ticket_id, event_category, event_starting_value_name order by event_started_at desc, event_ended_at desc)
            as event_starting_value_activity_rank_desc
    from
        merged_events
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(
            [
                'ranked_activity.ticket_id',
                'ranked_activity.event_category',
                'ranked_activity.event_started_at',
                'ranked_activity.event_starting_name',
                'ranked_activity.event_ending_value_raw',
                'ranked_activity.event_ended_at'
            ])
        }} as event_history_unique_id,
        ranked_activity.tickets_field_history_unique_id,
        ranked_activity.ticket_id,
        root.root_ticket_id,
        ranked_activity.author_user_id,
        ranked_activity.event_assigned_agent_id,
        ranked_activity.event_assigned_group_id,

        ranked_activity.event_category,
        ranked_activity.event_starting_name,
        ranked_activity.event_ending_name,
        ranked_activity.event_starting_value_name,
        ranked_activity.event_ending_value_name,
        ranked_activity.event_starting_value_raw,
        ranked_activity.event_ending_value_raw,
        ranked_activity.author_name,
        ranked_activity.author_role,
        ranked_activity.event_assigned_group,
        ranked_activity.event_assigned_group_category,
        ranked_activity.event_assigned_group_subcategory,
        ranked_activity.event_assigned_agent_name,
        ranked_activity.event_status,
        ranked_activity.previous_field_value,
        ranked_activity.movement_event_subcategory,
        ranked_activity.movement_event_moved_from_tool,
        ranked_activity.movement_event_moved_to_tool,

        ranked_activity.event_category_activity_rank_asc,
        ranked_activity.event_category_activity_rank_desc,
        ranked_activity.event_starting_value_activity_rank_asc,
        ranked_activity.event_starting_value_activity_rank_desc,
        ranked_activity.movement_chain_depth,

        iff(ranked_activity.event_category_activity_rank_asc = 1, true, false) as is_event_category_first_activity,
        iff(ranked_activity.event_category_activity_rank_desc = 1, true, false) as is_event_category_last_activity,
        iff(agent_ooo.tag is not null, true, false) as is_agent_ooo,
        ai_thank_you.tag is not null as is_ai_thank_you,
        ranked_activity.is_automation_author,
        ranked_activity.is_escalation_declined,
        ranked_activity.is_duplicate_movement,
        ranked_activity.movement_duplication_group,
        array_contains(ranked_activity.event_category::variant, {{ movement_event_categories }}) as is_movement_event_category,

        ranked_activity.event_started_at,
        ranked_activity.event_ended_at,
        coalesce(ranked_activity.event_ended_at, closed.closed_at, current_timestamp()) as event_duration_ended_at,
        ranked_activity.movement_event_solved_at,

        timestampdiff('seconds', ranked_activity.event_started_at, event_duration_ended_at)
            as event_duration_in_seconds,
        {{ datediff_seconds_excluding_weekends('ranked_activity.event_started_at', 'event_duration_ended_at') }}
            as event_duration_in_business_seconds,

        min(iff(conversation.role = 'agent', conversation.created, null)) as agent_response_at,
        min(iff(conversation.role = 'end-user', conversation.created, null)) as end_user_response_at,

        greatest(timestampdiff('seconds', ranked_activity.event_started_at, agent_response_at), 0) as agent_response_time_in_seconds,

        (ranked_activity.event_category in {{ surface_in_marts }}) as is_surfaced_to_marts,
        -- below field indicates whether a ticket moving to "open" should be counted towards CX volume
        -- false for all groups other than CX (L1 and L2 Support) and any status changes that aren't "open"
        -- false when the previous status was 'pending' (as this was recently included in reopening logic)
        -- false when event category is not status
        iff(
            ranked_activity.event_starting_value_name not in ('reopened', 'first_opened')
            or ranked_activity.event_assigned_group_category not in ('L1 Support', 'L2 Support')
            or ranked_activity.previous_field_value = 'pending'
            or ranked_activity.event_category != 'status',
            false,
            -- below case statement defaults to false unless the following cases are true
            case
                -- first_opened always counts
                when ranked_activity.event_starting_value_name = 'first_opened'
                    then true
                -- reopenings from 'solved' by admin/agent where the user is not JIRA (specified IDs are JIRA users)
                when
                    ranked_activity.author_role in ('admin', 'agent') and ranked_activity.previous_field_value = 'solved'
                    and ranked_activity.author_user_id not in ('384010408438', '9663047298449')
                    then true
                -- reopenings by end-user or when no user is recorded AND end user left a comment after the reopening
                when coalesce(ranked_activity.author_role, 'end-user') = 'end-user' and end_user_response_at is not null
                    then true
                -- reopenings by Jira automations/users
                -- JIRA users used to also include '384005931138', '4957301690897' but these haven't been used for over a year
                when ranked_activity.author_user_id in ('384010408438', '9663047298449')
                    then true
                -- in all other cases then it IS NOT CX volume
                else
                    false
            end
        ) as is_cx_volume,
        iff(
            ranked_activity.previous_field_value in ('open', 'new') and ranked_activity.event_starting_value_name in ('pending', 'hold', 'solved'),
            true,
            false
        ) as is_cx_productivity, -- https://letsdeel.slack.com/archives/C08PS35ES2E/p1748597469141769?thread_ts=1747218518.767789&cid=C08PS35ES2E
        /*
        the field below categorises these volume types, based on the role of the user opening the ticket and the status it came from
        - reopenings from hold, by an agent and by jira are just counted as 'openings' in the CX world.
        This is because we only want to consider reopenings as cases where the end user triggered it
        However other cases should still be considered as CX volume so that it can be factored into the reopening denominator.
        This logic was recently confirmed by Dhruv.
         */
        iff(
            not is_cx_volume, null,
            case
                when ranked_activity.event_starting_value_name = 'first_opened'
                    then 'new'
                when ranked_activity.previous_field_value = 'hold'
                    then 'opened_from_hold'
                when coalesce(ranked_activity.author_role, 'end-user') = 'end-user'
                    then 'reopened_by_end_user'
                when ranked_activity.author_role = 'agent'
                    then 'opened_by_agent'
                when ranked_activity.author_user_id in ('384010408438', '384005931138', '4957301690897', '9663047298449')
                    then 'opened_by_jira'
                when is_ai_thank_you
                    then 'reopened_ai_thank_you'
                else 'other'
            end
        ) as cx_volume_type,
        iff(
            not is_cx_productivity, null,
            ranked_activity.previous_field_value || '_to_' || ranked_activity.event_starting_value_raw
        ) as cx_productivity_type,

        case
            when is_movement_event_category = true
                then 'movement'
            when ranked_activity.event_category in ('assign', 'unassign')
                then 'assign'
            when ranked_activity.event_category in ('group', 'no_group')
                then 'group'
            else ranked_activity.event_category
        end as event_category_type
    from
        ranked_activity

        left join root_ticket_mapping as root
            on ranked_activity.ticket_id = root.ticket_id

        left join ticket_closed_timestamp as closed
            on ranked_activity.ticket_id = closed.ticket_id

        left join base_conversation as conversation
            on
                ranked_activity.ticket_id = conversation.ticket_id
                -- join below filters for only the conversation comments that occurred during the event (after event_start and before event_end)
                and (
                    (ranked_activity.event_started_at - interval '2 second') <= conversation.created
                    and coalesce(ranked_activity.event_ended_at, current_timestamp) >= conversation.created
                )

        left join tags_history as agent_ooo
            on
                ranked_activity.ticket_id = agent_ooo.ticket_id
                -- filters only for tags added at the same time that the field was changed
                and ranked_activity.event_started_at = agent_ooo.updated
                and agent_ooo.tag = 'agent_ooo'

        left join tags_history as ai_thank_you
            on
                ranked_activity.ticket_id = ai_thank_you.ticket_id
                -- filters only for tags added within 2 minutes after the event
                and datediff(second, ranked_activity.event_started_at, ai_thank_you.updated) < 120
                and ai_thank_you.tag = 'ai-thank-you'

    group by all
)

select * exclude is_ai_thank_you,
        rank() over (partition by ticket_id, event_category order by event_duration_in_seconds asc) as event_duration_sequence_order_asc,
        rank() over (partition by ticket_id, event_category order by event_duration_in_seconds desc) as event_duration_sequence_order_desc
from final
