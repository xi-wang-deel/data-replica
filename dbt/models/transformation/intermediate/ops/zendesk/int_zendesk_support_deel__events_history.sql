-- int_zendesk_support_deel__events_history.sql

{{ config(
    materialized = 'incremental',
    schema = 'ops',
    transient = false,
    unique_key = 'event_history_unique_id',
    incremental_strategy = 'merge',
    on_schema_change = 'sync_all_columns',
    tags = ['zendesk_support', 'weekly_full_refresh']
) }}

with tickets_with_changes as ( -- CTE to get all tickets that have updated events since the last update. This is so we can rebuild all the window functions
    select distinct ticket_id
    from {{ ref('int_zendesk_support_deel__events_unioned') }}
    where
        not is_event_closed -- get events that are still open (ie. they do not have an ended timestamp or the ticket is not closed AND they are not an unsolved movement event)
        or event_ended_at > (select max({{ this }}.event_started_at) from {{ this }}) -- get events that have ended since the last update
        or event_started_at > (select max({{ this }}.event_started_at) from {{ this }}) -- get events that have started since the last update
),

int_events_unioned as (
    select events.*
    from {{ ref('int_zendesk_support_deel__events_unioned') }} as events
        {% if is_incremental() %} --noqa
            inner join tickets_with_changes as changes --noqa
                on events.ticket_id = changes.ticket_id --noqa
        {% endif %} --noqa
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
            as event_starting_value_activity_rank_desc,
        rank() over (partition by ticket_id, event_category order by event_duration_in_seconds asc) as event_duration_sequence_order_asc,
        rank() over (partition by ticket_id, event_category order by event_duration_in_seconds desc) as event_duration_sequence_order_desc
    from
        int_events_unioned
),

final as (
    select
        -- Primary key
        event_history_unique_id,

        -- IDs
        tickets_field_history_unique_id,
        ticket_id,
        root_ticket_id,
        author_user_id,
        event_assigned_agent_id,
        event_assigned_group_id,

        -- Strings
        event_category,
        event_starting_name,
        event_ending_name,
        event_starting_value_name,
        event_ending_value_name,
        event_starting_value_raw,
        event_ending_value_raw,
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
        event_category_type,
        cx_volume_type,
        cx_productivity_type,

        -- Numerics
        event_category_activity_rank_asc,
        event_category_activity_rank_desc,
        event_starting_value_activity_rank_asc,
        event_starting_value_activity_rank_desc,
        movement_chain_depth,
        event_duration_sequence_order_asc,
        event_duration_sequence_order_desc,
        event_duration_in_seconds,
        event_duration_in_business_seconds,
        agent_response_time_in_seconds,

        -- Booleans
        iff(event_category_activity_rank_asc = 1, true, false) as is_event_category_first_activity,
        iff(event_category_activity_rank_desc = 1, true, false) as is_event_category_last_activity,
        is_automation_author,
        is_escalation_declined,
        is_duplicate_movement,
        movement_duplication_group,
        is_movement_event_category,
        is_surfaced_to_marts,
        is_cx_volume,
        is_event_closed,
        is_cx_productivity, -- https://letsdeel.slack.com/archives/C08PS35ES2E/p1748597469141769?thread_ts=1747218518.767789&cid=C08PS35ES2E

        -- Timestamps
        event_started_at,
        event_ended_at,
        event_duration_ended_at,
        movement_event_solved_at,
        agent_response_at,
        end_user_response_at

    from ranked_activity

)

select
    *,
    -- Identify incremental records
    {% if is_incremental() -%} --noqa: disable=PRS
        'incremental'::text
    {%- else -%}
        'full'::text
    {%- endif %} as build_source,
    current_timestamp as row_last_updated_at
from final
