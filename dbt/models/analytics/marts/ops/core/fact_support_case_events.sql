-- fact_support_case_events.sql

{{
  config(
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'table',
    schema = 'ops',
    tags = ['hourly']
  )
}}

with int_support_case_events as (
    select *
    from {{ ref('int_support_case_components') }}
),

int_zendesk_users as (
    select *
    from {{ ref('int_zendesk_support_deel__users') }}
),

stg_groups as (
    select *
    from {{ ref('stg_zendesk_support_deel__groups') }}
),

final as (
    select
        -- Primary key
        events.unique_key,

        -- IDs
        events.root_ticket_id,
        events.agent_user_id,
        case
            when events.event in ('pending', 'solved')
                then null
            else events.agent_user_id
        end as active_agent_user_id,
        events.group_id,
        case
            when events.event in ('pending', 'solved')
                then null
            else events.group_id
        end as active_group_id,
        events.active_ticket_id,

        -- Strings
        users.name as agent_name,
        users.email as agent_email,
        groups.group_level as team_level,
        groups.name as zendesk_group,
        groups.ops_department,
        coalesce(groups.group_subcategory, groups.group_category) as team,
        case
            when events.event in ('ai_chat')
                then 'ai_chat'
            when events.event not in ('pending', 'solved')
                then events.escalation_level
            when events.event = 'pending'
                then 'customer_idle_time'
            when events.event = 'solved'
                then 'no_deel_action_required'
        end as process,
        case
            when events.event in ('agent_chat', 'ai_chat')
                then 'chat'
            when events.event in ('pending', 'solved')
                then 'customer'
            else 'internal'
        end as side,
        case
            when events.event = 'closed'
                then 'closed_until_followup'
            else events.event
        end as event_reformat,
        case
            when events.event in ('open', 'hold', 'agent_active', 'agent_chat')
                then 'agent_productive_time'
            when events.event = 'pending'
                then 'customer_idle_time'
            when events.event in ('solved', 'closed')
                then 'no_deel_action_required'
            else events.event
        end as metric,
        events.escalation_group,
        events.escalation_level,
        events.escalation_chain_depth,

        -- Timestamps
        events.start_at,
        events.end_at,

        -- Numerics
        events.duration_seconds

    from
        int_support_case_events as events
        left join int_zendesk_users as users
            on events.agent_user_id = users.user_id
        left join stg_groups as groups
            on events.group_id = groups.group_id
)

select final.* rename event_reformat as event
from final
