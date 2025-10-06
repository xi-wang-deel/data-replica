--zendesk_support_deel__agent_handling_time.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'zendesk_support',
    tags = ['zendesk_support'],
    enabled = false
) }}

with ooo_tag as (
    select *
    from
        {{ ref('stg_zendesk_support_deel__tickets_tag_history') }}
    where tag = 'agent_ooo'
),

base_conversation as (
    select *
    from
        {{ ref('int_zendesk_support_deel__tickets_base_conversation') }}
    where role = 'agent'
),

ticket_field_history as (
    select *
    from
        {{ ref('int_zendesk_support_deel__tickets_field_history') }}
    where
        field_name in ('status', 'assignee_id')
        and value is not null
),

ticket_handling as (
    select
        t.ticket_id,
        t.field_name,
        t.updated,
        t.value,
        t.group_assigned,
        t.group_assigned_category,
        last_value(iff(t.field_name = 'status', t.value, null) ignore nulls)
            over (partition by t.ticket_id order by t.updated, t.value rows between unbounded preceding and current row)
            as current_status,
        last_value(iff(t.field_name = 'assignee_id', t.value, null) ignore nulls)
            over (partition by t.ticket_id order by t.updated, t.value rows between unbounded preceding and current row)
            as curent_agent_assigned_id,
        lead(t.updated) over (partition by t.ticket_id order by t.updated asc) as following_status_or_assignee_update,
        lead(t.value) over (partition by t.ticket_id order by t.updated asc) as following_status_or_assignee_value,
        tth.tag

    from
        ticket_field_history as t
        left join ooo_tag as tth
            on
                t.ticket_id = tth.ticket_id
                and t.updated = tth.updated
),

final as (
    select
    -- IDs
        {{ dbt_utils.generate_surrogate_key(['t.updated', 't.ticket_id']) }} as key,
        t.ticket_id,
        t.curent_agent_assigned_id as agent_id,

        -- Strings
        t.group_assigned,
        t.group_assigned_category,
        iff((t.value) not in ('open', 'hold', 'pending', 'solved', 'closed', 'deleted'), 'assignment', t.value) as handling_starting_event,
        iff(
            (t.following_status_or_assignee_value) not in ('open', 'hold', 'pending', 'solved', 'closed', 'deleted'),
            'assignment',
            t.following_status_or_assignee_value
        ) as handling_ending_event,

        -- Numerics

        -- Booleans
        iff(t.tag is not null, true, false) as is_agent_ooo,

        -- Dates

        -- Timestamps
        t.updated as handled_at,
        t.following_status_or_assignee_update as handling_ended_at,
        min(bc.created) as response_time_at,
        rank() over (partition by t.ticket_id order by t.updated) as handling_rank

    -- Semi-structured data

    from
        ticket_handling as t
        left join base_conversation as bc
            on
                t.ticket_id = bc.ticket_id
                and (
                    bc.created >= (t.updated - interval '2 second')
                    and t.following_status_or_assignee_update >= bc.created
                )
    where t.current_status not in ('new', 'pending', 'hold', 'solved', 'closed')
    --and t.tag is null
    group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10
    order by t.updated asc--noqa: AM06
)

select *
from final
