--int_zendesk_support_deel__events_history.sql

{{ config(
    materialized = 'table',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with ticket_field_history_base as (
    select *
    from {{ ref('base__zendesk_support_deel__tickets_field_history') }}

    where
        field_name in ('status', 'assignee_id', 'group_id')
),

tickets_field_history_window_functions as (
    /*
    This CTE calculates some window functions that are needed for both event types below to avoid repeating them
    */
    select
        *,
        -- current values at time of event
        last_value(iff(field_name = 'group_id', field_value, null) ignore nulls)
            over (partition by ticket_id order by field_updated_at rows between unbounded preceding and current row)
            as group_assigned,
        last_value(iff(field_name = 'assignee_id', field_value_raw, null) ignore nulls)
            over (partition by ticket_id order by field_updated_at, field_value_raw rows between unbounded preceding and current row)
            as assigned_agent_id,
        last_value(iff(field_name = 'status', field_value, null) ignore nulls)
            over (partition by ticket_id order by field_updated_at rows between unbounded preceding and current row)
            as status_at_event_time,
        -- additional calculations
        lag(field_value) over (partition by ticket_id, field_name order by field_updated_at) as previous_field_value,
        count(iff(field_value = 'open', field_value, null))
            over (partition by ticket_id order by field_updated_at rows between unbounded preceding and current row)
            as count_open_ticket

    from
        ticket_field_history_base
),

base_conversation as (
    select *
    from {{ ref('int_zendesk_support_deel__tickets_base_conversation') }}
    where role = 'agent'
),

ticket_field_events as (
    select
        --IDs
        ticket_id,
        tickets_field_history_unique_id,
        user_id as author_user_id,
        assigned_agent_id as event_assigned_agent_id,

        -- Strings
        iff(field_name = 'assignee_id', 'assign', 'status') as event_category,
        event_category as event_starting_name,
        iff(is_update_active = true, null, event_category) as event_ending_name,
        iff(
            field_value = 'open' and count_open_ticket > 1 and previous_field_value in ('hold', 'solved'),
            'reopened',
            field_value)
            as event_starting_value_name,
        lead(event_starting_value_name) over (partition by ticket_id, event_category order by field_updated_at) as event_ending_value_name,
        field_value_raw as event_starting_value_raw,
        lead(field_value_raw) over (partition by ticket_id, event_category order by field_updated_at) as event_ending_value_raw,
        updated_by_user_name as author_name,
        updated_by_user_role as author_role,
        group_assigned as event_group_assigned,
        status_at_event_time as event_status,

        -- Timestamps
        field_updated_at as event_started_at,
        lead(event_started_at) over (partition by ticket_id, event_category order by event_started_at) as event_ended_at

        -- Booleans

    from tickets_field_history_window_functions

    where
        field_name in ('status', 'assignee_id')
        and field_value_raw is not null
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
        event_group_assigned,
        event_status,

        -- Timestamps
        event_started_at,
        lead(event_started_at) over (partition by ticket_id order by event_started_at) as event_ended_at

        -- Booleans

    from ticket_field_events
),

merged_events as (
    select *
    from ticket_field_events
    union all
    select *
    from custom_events
    -- filter out events that are in a waiting status as these do not count as handlings
    where event_status not in ('new', 'pending', 'hold', 'solved', 'closed')
),

ranked_activity as (
    select
        *,
        row_number()
            over (partition by ticket_id, event_category order by event_started_at, event_ended_at)
            as event_category_activity_rank_asc,
        row_number()
            over (partition by ticket_id, event_category order by event_started_at desc, event_ended_at desc)
            as event_category_activity_rank_desc
    from
        merged_events
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(
            ['ranked_activity.ticket_id', 'ranked_activity.event_category', 'ranked_activity.event_started_at', 'ranked_activity.event_starting_name']) }}
            as event_history_unique_id,
        ranked_activity.ticket_id,
        ranked_activity.author_user_id,
        ranked_activity.event_assigned_agent_id,

        ranked_activity.event_category,
        ranked_activity.event_starting_name,
        ranked_activity.event_ending_name,
        ranked_activity.event_starting_value_name,
        ranked_activity.event_ending_value_name,
        ranked_activity.event_starting_value_raw,
        ranked_activity.event_ending_value_raw,
        ranked_activity.author_name,
        ranked_activity.author_role,
        ranked_activity.event_group_assigned,
        ranked_activity.event_status,

        ranked_activity.event_category_activity_rank_asc as event_category_activity_rank,

        iff(ranked_activity.event_category_activity_rank_asc = 1, true, false) as is_event_category_first_activity,
        iff(ranked_activity.event_category_activity_rank_desc = 1, true, false) as is_event_category_last_activity,

        ranked_activity.event_started_at,
        ranked_activity.event_ended_at,

        timestampdiff('seconds', ranked_activity.event_started_at, coalesce(ranked_activity.event_ended_at, current_timestamp))
            as event_duration_in_seconds,
        greatest(timestampdiff('seconds', ranked_activity.event_started_at, min(conversation.created)), 0) as response_time_in_seconds,

        min(conversation.created) as response_at

    from
        ranked_activity

        left join base_conversation as conversation
            on
                ranked_activity.ticket_id = conversation.ticket_id
                -- join below filters for only the conversation comments that occurred during the event (after event_start and before event_end)
                and (
                    (ranked_activity.event_started_at - interval '2 second') <= conversation.created
                    and ranked_activity.event_ended_at >= conversation.created
                )

    {{ dbt_utils.group_by(n=21) }}
)

select *
from final
