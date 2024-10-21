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
        lower(replace(t.first_group_category_ever, ' ', '_')) as first_group_category,
        lower(replace(g.group_subcategory, ' ', '_')) as first_group_subcategory,
        g.group_level as first_group_level,
        coalesce(t.tags_deescalate_to_support, false) as is_incorrect_escalation,
        coalesce(t.is_tagged_dsat or t.has_tag_dsat_remediation, false) as is_dsat_ticket,
        coalesce(t.is_deescalated_to_cx_by_hrx, false) as is_deescalated_to_cx_by_hrx,
        coalesce(t.is_declined_escalation_ticket, false) as is_escalation_declined,
        coalesce(t.tags_escalated_from_support, false) as is_escalated_from_support
    from {{ ref('int_zendesk_support_deel__tickets') }} as t
        left join {{ ref('stg_zendesk_support_deel__groups') }} as g
            on t.first_group_id_ever = g.group_id
),

escalation_chain as ( -- This CTE creates a chain of escalations, based on the escalated_from_ticket_id
    -- Base case - get tickets that are the starting point (no escalated_from_ticket_id)
    select
        t.ticket_id as current_ticket_id,
        t.ticket_id as root_ticket_id,  -- Original ticket starts as itself
        t.escalated_from_ticket_id,
        0 as escalation_depth  -- Initial depth is 0 for the original ticket
    from tickets as t
    where t.escalated_from_ticket_id is null  -- Only original tickets, no escalation

    union all

    -- Recursive case - get escalated tickets from the previous step
    select
        t.ticket_id as current_ticket_id,
        ec.root_ticket_id, -- Keep the original ticket ID from the previous step
        t.escalated_from_ticket_id,
        ec.escalation_depth + 1 as escalation_depth -- Increase the depth for each escalation
    from tickets as t
        inner join escalation_chain as ec
            on t.escalated_from_ticket_id = ec.current_ticket_id  -- Follow the escalation chain
),

movements as (
    select
        c.root_ticket_id,  -- The ticket with no escalation (root ticket)
        'escalation' as movement_type,
        c.escalated_from_ticket_id as original_ticket_id,
        e.escalator_user_id as movement_author_id,
        iff(e.is_escalated_from_support, 'L1', o.first_group_level) as moved_from_level,
        coalesce(o.first_group_subcategory, o.first_group_category) as moved_from_group,
        e.created_at as moved_at,
        c.current_ticket_id as linked_ticket_id,
        e.first_group_level as moved_to_level,
        e.first_group_category as moved_to_group,
        c.escalation_depth as chain_depth,
        e.is_incorrect_escalation,
        e.is_escalation_declined
    from escalation_chain as c
        left join tickets as o
            on c.escalated_from_ticket_id = o.ticket_id
        left join tickets as e
            on c.current_ticket_id = e.ticket_id
    where
        c.escalation_depth > 0 -- remove original ticket creation
        and e.transferred_from_ticket_id is null -- remove transfers between L2
        and e.follow_up_from_ticket_id is null -- remove follow ups
        and moved_from_level != moved_to_level -- remove transfers between CX and CX
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['original_ticket_id', 'linked_ticket_id']) }} as unique_key, -- whilst tickets can be deescalated (so original -> new and new -> original), each movement direction should only happen once
        root_ticket_id,
        original_ticket_id,
        linked_ticket_id,
        movement_author_id,

        -- Strings
        movement_type,
        moved_from_level,
        moved_to_level,
        moved_from_group,
        moved_to_group,

        -- Numerics
        chain_depth,

        -- Booleans
        is_incorrect_escalation,
        is_escalation_declined,

        -- Timestamps
        moved_at

    from movements
)

select *
from final
