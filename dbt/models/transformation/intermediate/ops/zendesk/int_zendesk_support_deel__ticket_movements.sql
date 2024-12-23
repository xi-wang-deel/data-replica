-- int_zendesk_support_deel__ticket_movements.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['zendesk_support']
) }}

with recursive
/*
 Using recursive CTE in the model to create the ticket movements chain.
 Each ticket can link to one "escalated from", one "transferred from" and one "follow up from" ticket, and these ticket movements can build on each other and one ticket can escalate multiple times.
 eg.
    ticket A -> ticket B : ticket_id = B and escalated_from_ticket_id = A
    ticket B -> ticket C : ticket_id = C and escalated_from_ticket_id = B, ticket_id = B and escalated_from_ticket_id = A
    ticket B -> ticket D : ticket_id = D and escalated_from_ticket_id = B, ticket_id = B and escalated_from_ticket_id = A
 This example creates several chains of ticket movements, all linking to our root ticket A.
 Because we don't know how many links the chain might have, recursive CTEs are needed here to join tickets onto the chain as many times as needed, whilst still linking back to our root ticket.
 */
tickets as (
    select
        t.ticket_id,
        t.escalated_from_ticket_id,
        t.follow_up_from_ticket_id,
        t.transferred_from_ticket_id,
        t.escalator_user_id,
        t.created_at,
        t.status,
        lower(replace(t.first_group_category_ever, ' ', '_')) as first_group_category,
        lower(replace(g.group_subcategory, ' ', '_')) as first_group_subcategory,
        g.group_level as first_group_level,
        coalesce(t.tags_deescalate_to_support, false) as is_incorrect_escalation,
        coalesce(t.is_tagged_dsat or t.has_tag_dsat_remediation, false) as is_dsat_ticket,
        coalesce(t.is_deescalated_to_cx_by_hrx, false) as is_deescalated_to_cx_by_hrx,
        coalesce(t.is_declined_escalation_ticket, false) as is_escalation_declined,
        coalesce(t.tags_escalated_from_support, false) as is_escalated_from_support,
        t.tag_escalation_declined_at as escalation_declined_at,
        t.tag_l1_incorrect_level_raise_at as incorrect_escalation_at,
        t.escalation_declined_user_id,
        t.escalation_decline_reason,
        t.is_tagged_customer_escalation as is_operational_escalation,
        t.is_tagged_operational_escalation as is_customer_escalation
    from {{ ref('int_zendesk_support_deel__tickets') }} as t
        left join {{ ref('stg_zendesk_support_deel__groups') }} as g
            on t.first_group_id_ever = g.group_id
),

jira_escalations as (
    select
        jira.*,
        users.zendesk_user_id as first_incorrectly_escalated_zendesk_user_id,
        split(jira.issue_type, ' - ')[0]::text as issue_type_team,
        lower(replace(issue_type_team, ' ', '_')) as group_category,
        lower(replace(jira.correct_team, ' ', '_')) as correct_team_formatted,
        'wrong_team_should_be_' || correct_team_formatted as incorrect_escalation_reason
    from {{ ref('int_zendesk_support_deel__jira_links') }} as jira
        left join {{ ref('int_deel_employees') }} as users
            on jira.first_incorrectly_escalated_jira_user_id = users.jira_user_id
),

users as (
    select
        user_id,
        name,
        role
    from {{ ref('int_zendesk_support_deel__users') }}
),

escalated_tickets as (
    select
        ticket_id as escalated_ticket_id,
        null as escalated_issue_key,
        escalated_from_ticket_id as original_ticket_id
    from tickets

    union all

    select distinct
        null as escalated_ticket_id,
        jira_issue_key as escalated_issue_key,
        ticket_id as original_ticket_id
    from jira_escalations
),

escalation_chain as ( -- This CTE creates a chain of escalations, based on the escalated_from_ticket_id
    -- Base case - get tickets that are the starting point (no escalated_from_ticket_id)
    select
        t.escalated_ticket_id as current_ticket_id,
        t.escalated_ticket_id as root_ticket_id,  -- Original ticket starts as itself
        t.original_ticket_id,
        t.escalated_issue_key,
        0 as escalation_depth  -- Initial depth is 0 for the original ticket
    from escalated_tickets as t
    where
        t.original_ticket_id is null  -- Only original tickets, no escalation

    union all

    -- Recursive case - get escalated tickets from the previous step
    select
        t.escalated_ticket_id as current_ticket_id,
        ec.root_ticket_id, -- Keep the original ticket ID from the previous step
        t.original_ticket_id,
        t.escalated_issue_key,
        ec.escalation_depth + 1 as escalation_depth -- Increase the depth for each escalation
    from escalated_tickets as t
        inner join escalation_chain as ec
            on t.original_ticket_id = ec.current_ticket_id  -- Follow the escalation chain
),

movements as (
    select
        c.root_ticket_id,  -- The ticket with no escalation (root ticket)
        'escalation' as movement_type,
        c.original_ticket_id,
        e.escalator_user_id as movement_author_id,
        iff(e.is_escalated_from_support, 'L1', o.first_group_level) as moved_from_level,
        coalesce(o.first_group_subcategory, o.first_group_category) as moved_from_group,
        coalesce(e.created_at, j.jira_link_created_at) as moved_at,
        c.current_ticket_id as linked_ticket_id,
        c.escalated_issue_key as linked_issue_key,
        coalesce(e.first_group_level, 'L3') as moved_to_level,
        coalesce(e.first_group_category, j.group_category) as moved_to_group,
        'zendesk' as moved_from_tool,
        iff(c.escalated_issue_key is not null, 'jira', 'zendesk') as moved_to_tool,
        c.escalation_depth as chain_depth,
        coalesce(
            e.is_escalation_declined, -- new de-escalation macro tags
            e.is_incorrect_escalation, -- old de-escalation macro tags
            j.was_incorrectly_escalated, -- jira de-escalation indicator
            false
        ) as is_escalation_declined,
        coalesce(
            e.escalation_declined_at, -- new de-escalation macro tags
            e.incorrect_escalation_at, -- old de-escalation macro tags
            j.first_incorrectly_escalated_at -- jira de-escalation indicator
        ) as escalation_declined_at,
        e.status,
        j.jira_resolved_at as jira_issue_resolved_at,
        coalesce(
            e.escalation_declined_user_id, -- user ID of the agent who added the declined escalation tag
            j.first_incorrectly_escalated_zendesk_user_id -- ZD user ID that aligns with the Jira user declining the escalation
        ) as escalation_declined_user_id,
        coalesce(
            e.escalation_decline_reason, -- new escalation macro reason
            j.incorrect_escalation_reason -- jira decline reason from "FOR INCORRECTLY REQUESTED - Where this ticket should have been created?" field
        ) as escalation_decline_reason,
        case
            when e.is_operational_escalation = true
                then 'rfi'
            when e.is_customer_escalation = true
                then 'handoff'
            else 'unknown'
        end as escalation_reason
    from escalation_chain as c
        left join tickets as o
            on c.original_ticket_id = o.ticket_id
        left join tickets as e
            on c.current_ticket_id = e.ticket_id
        left join jira_escalations as j
            on
                c.escalated_issue_key::string = j.jira_issue_key::string
                and c.original_ticket_id = j.ticket_id
    where
        c.escalation_depth > 0 -- remove original ticket creation
        and e.transferred_from_ticket_id is null -- remove transfers between L2
        and e.follow_up_from_ticket_id is null -- remove follow ups
        and moved_from_level != moved_to_level -- remove transfers between CX and CX
),

deescalations as ( -- This CTE creates records for each of the declined escalations. This means when the `escalation_declined` tag is added, the ticket returns to the escalating group/level
    select
        m.root_ticket_id,
        m.linked_ticket_id as original_ticket_id,
        m.linked_issue_key as original_issue_key,
        m.original_ticket_id as linked_ticket_id,
        null as linked_issue_key,
        m.escalation_declined_user_id as movement_author_id,
        'deescalation' as movement_type,
        m.moved_to_tool as moved_from_tool,
        m.moved_from_tool as moved_to_tool,
        m.moved_to_level as moved_from_level,
        m.moved_from_level as moved_to_level,
        m.moved_to_group as moved_from_group,
        m.moved_from_group as moved_to_group,
        m.chain_depth - 1 as chain_depth,
        false as is_escalation_declined,
        m.escalation_declined_at as moved_at,
        null as jira_issue_resolved_at,
        m.escalation_decline_reason as movement_reason

    from movements as m
    where is_escalation_declined = true
),

joined_movements as (
    select
        root_ticket_id,
        original_ticket_id,
        null as original_issue_key,
        linked_ticket_id,
        linked_issue_key,
        movement_author_id,
        movement_type,
        moved_from_tool,
        moved_to_tool,
        moved_from_level,
        moved_to_level,
        moved_from_group,
        moved_to_group,
        chain_depth,
        is_escalation_declined,
        moved_at,
        jira_issue_resolved_at,
        escalation_reason as movement_reason

    from movements

    union all

    select *
    from deescalations
),

movement_end as (
    select
        {{ dbt_utils.generate_surrogate_key(
            ['movement.original_ticket_id', 'movement.linked_ticket_id', 'movement.linked_issue_key', 'movement.original_issue_key']
        ) }} as temp_unique_key,
        movement.root_ticket_id,
        movement.original_ticket_id,
        movement.linked_ticket_id,
        movement.jira_issue_resolved_at,
        coalesce(min(next_movement.moved_at), movement.jira_issue_resolved_at) as movement_ended_at
    from
        joined_movements as movement

        left join joined_movements as next_movement
            on
                movement.linked_ticket_id = next_movement.original_ticket_id
                and movement.root_ticket_id = next_movement.root_ticket_id
                and movement.moved_at < next_movement.moved_at

    group by all
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(
            ['joined.original_ticket_id', 'joined.linked_ticket_id', 'joined.linked_issue_key', 'joined.original_issue_key']
        ) }} as unique_key, -- whilst tickets can be deescalated (so original -> new and new -> original), each movement direction should only happen once
        joined.root_ticket_id,
        joined.original_ticket_id,
        joined.original_issue_key,
        joined.linked_ticket_id,
        joined.linked_issue_key,
        joined.movement_author_id,

        -- Strings
        joined.movement_type,
        joined.moved_from_tool,
        joined.moved_to_tool,
        joined.moved_from_level,
        joined.moved_to_level,
        joined.moved_from_group,
        joined.moved_to_group,
        joined.movement_reason,
        users.name as movement_author_name,
        users.role as movement_author_role,

        -- Numerics
        joined.chain_depth,
        row_number() over (partition by joined.root_ticket_id order by joined.moved_at asc) as movement_order_asc,
        row_number() over (partition by joined.root_ticket_id order by joined.moved_at desc) as movement_order_desc,

        -- Booleans
        joined.is_escalation_declined,

        -- Timestamps
        joined.moved_at,
        ending.movement_ended_at

    from
        joined_movements as joined

        left join movement_end as ending
            on unique_key = ending.temp_unique_key

        left join users as users
            on joined.movement_author_id = users.user_id
)

select *
from final
