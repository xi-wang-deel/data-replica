--zendesk_support_deel__events_history.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'zendesk',
    tags = ['zendesk_support']
) }}

with final as (
    select
        -- IDs
        event_history_unique_id,
        tickets_field_history_unique_id,
        ticket_id,
        author_user_id,
        event_assigned_agent_id,
        event_assigned_group_id,
        root_ticket_id,

        -- Strings
        event_category,
        iff(
            event_category in ('escalation', 'deescalation', 'transfer'),
            (event_starting_name || ' - ' || movement_event_moved_from_tool),
            event_starting_name
        ) as event_starting_name,
        event_starting_value_name,
        event_starting_value_raw,
        iff(
            event_category in ('escalation', 'deescalation', 'transfer'),
            (event_ending_name || ' - ' || movement_event_moved_to_tool),
            event_ending_name
        ) as event_ending_name,
        event_ending_value_name,
        event_ending_value_raw,
        author_name,
        author_role,
        event_assigned_group,
        event_assigned_group_category,
        event_status,
        coalesce(
            event_movement_subcategory, -- this only applies to movement events eg escalations
            case
                when is_event_category_first_activity = true then concat('initial ', event_starting_name)
                when
                    is_event_category_first_activity = false
                    and is_event_category_last_activity = false
                    then concat(event_starting_name, ' update')
                when is_event_category_last_activity = true then concat('last ', event_starting_name)
            end
        ) as event_subcategory,

        -- Numerics
        event_category_activity_rank_asc,
        event_category_activity_rank_desc,
        event_starting_value_activity_rank_asc,
        event_starting_value_activity_rank_desc,
        event_duration_in_seconds,
        agent_response_time_in_seconds as response_time_in_seconds,

        -- Booleans
        is_event_category_first_activity,
        is_event_category_last_activity,
        is_cx_volume,
        is_cx_productivity,
        cx_volume_type,
        is_agent_ooo,
        is_automation_author,

        -- Dates

        -- Timestamps
        event_started_at,
        event_ended_at,
        agent_response_at as response_at

        -- Semi-structured data

    from
        {{ ref('int_zendesk_support_deel__events_history') }}

    where event_category in (
        'assign',
        'group',
        'status',
        'handling',
        'escalation',
        'deescalation',
        'transfer',
        'follow_up'
    ) -- selecting only the event categories that we want to surface to marts
)

select *
from
    final
