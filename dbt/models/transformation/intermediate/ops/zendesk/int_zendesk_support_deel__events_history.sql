-- int_zendesk_support_deel__events_history.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['zendesk_support']
) }}

with ticket_field_history_base as (
    select *
    from {{ ref('int_zendesk_support_deel__tickets_field_history_rf') }}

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
        ticket_field_history_base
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
            when field_name = 'assignee_id' then 'assign'
            when field_name = 'group_id' then 'group'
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
        lead(event_starting_value_name) over (partition by ticket_id, event_category order by field_updated_at) as event_ending_value_name,
        field_value_raw as event_starting_value_raw,
        lead(field_value_raw) over (partition by ticket_id, event_category order by field_updated_at) as event_ending_value_raw,
        updated_by_user_name as author_name,
        updated_by_user_role as author_role,
        assigned_group_name as event_assigned_group,
        assigned_group_category as event_assigned_group_category,
        assigned_user_name as event_assigned_agent_name,
        ticket_status as event_status,
        previous_field_value,

        -- Timestamps
        field_updated_at as event_started_at,
        lead(event_started_at) over (partition by ticket_id, event_category order by event_started_at) as event_ended_at,

        -- Booleans
        is_updated_by_automation_user as is_automation_author

    from tickets_field_history_window_functions

    where
        field_name in ('status', 'assignee_id', 'group_id')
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
        event_assigned_agent_name,
        event_status,
        previous_field_value,

        -- Timestamps
        event_started_at,
        lead(event_started_at) over (partition by ticket_id order by event_started_at) as event_ended_at,

        -- Booleans
        is_automation_author

    from ticket_field_events

    where event_category in ('status', 'assign')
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
            as event_category_activity_rank_desc,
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
            ['ranked_activity.ticket_id', 'ranked_activity.event_category', 'ranked_activity.event_started_at', 'ranked_activity.event_starting_name']) }}
            as event_history_unique_id,
        ranked_activity.tickets_field_history_unique_id,
        ranked_activity.ticket_id,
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
        ranked_activity.event_assigned_agent_name,
        ranked_activity.event_status,
        ranked_activity.previous_field_value,

        ranked_activity.event_category_activity_rank_asc,
        ranked_activity.event_category_activity_rank_desc,
        ranked_activity.event_starting_value_activity_rank_asc,
        ranked_activity.event_starting_value_activity_rank_desc,

        iff(ranked_activity.event_category_activity_rank_asc = 1, true, false) as is_event_category_first_activity,
        iff(ranked_activity.event_category_activity_rank_desc = 1, true, false) as is_event_category_last_activity,
        iff(agent_ooo.tag is not null, true, false) as is_agent_ooo,
        ai_thank_you.tag is not null as is_ai_thank_you,
        ranked_activity.is_automation_author,

        ranked_activity.event_started_at,
        ranked_activity.event_ended_at,

        timestampdiff('seconds', ranked_activity.event_started_at, coalesce(ranked_activity.event_ended_at, current_timestamp))
            as event_duration_in_seconds,

        min(iff(conversation.role = 'agent', conversation.created, null)) as agent_response_at,
        min(iff(conversation.role = 'end-user', conversation.created, null)) as end_user_response_at,

        greatest(timestampdiff('seconds', ranked_activity.event_started_at, agent_response_at), 0) as agent_response_time_in_seconds,

        -- below field indicates whether a ticket moving to "open" should be counted towards CX volume
        -- false for all groups other than CX (L1 and L2 Support) and any status changes that aren't "open"
        -- false when the previous status was 'pending' or 'hold' (as this was recently included in reopening logic)
        -- false when event category is not status
        -- false when the reopening is due to a 'thank you' from the end user, indicated with an ai-thank-you tag
        iff(
            ranked_activity.event_starting_value_name not in ('reopened', 'first_opened')
            or ranked_activity.event_assigned_group_category not in ('L1 Support', 'L2 Support')
            or ranked_activity.previous_field_value in ('pending', 'hold')
            or ranked_activity.event_category != 'status'
            or is_ai_thank_you,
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
        ) as is_cx_volume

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

select * exclude is_ai_thank_you
from final
