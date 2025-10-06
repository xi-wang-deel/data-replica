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
int_tickets as (
    select *
    from {{ ref('int_zendesk_support_deel__tickets') }}
),

tickets as (
    select
        t.ticket_id,
        -- when follow ups/escalations/transfers happen, we sometimes see tickets inherit the fields from the original ticket
        -- ie. ticket A escalated to ticket B, ticket B transferred to ticket C.
        -- both ticket B and ticket C will have escalated_from_ticket_id = A.
        -- in order to not count both these movements, we establish a hierarchy of movements to take into account
        -- this order is; follow up, transfer, escalation.
        -- therefore, if we have a transferred from ticket and an escalated ticket, we take only the transferred from ticket because the escalated from ticket is incorrect
        -- and if we have a followup and a transfer ticket, we take only the followup from ticket
        follow_up_from.ticket_id as follow_up_from_ticket_id_filtered,
        iff(
            t.transferred_from_ticket_id is not null or follow_up_from_ticket_id_filtered is not null,
            null,
            t.escalated_from_ticket_id
        ) as escalated_from_ticket_id,
        t.follow_up_from_ticket_id,
        iff(follow_up_from_ticket_id_filtered is not null, null, t.transferred_from_ticket_id) as transferred_from_ticket_id,
        t.internal_request_original_ticket_id,
        t.deel_ai_conversation_id,
        t.escalator_user_id,
        t.submitter_id,
        t.created_at,
        t.status,
        t.support_internal_help_request_type,
        coalesce(lower(replace(t.first_group_category_ever, ' ', '_')), 'unknown_group') as first_group_category,
        g.group_subcategory_lower as first_group_subcategory,
        coalesce(g.group_level, 'Unknown') as first_group_level,
        t.tags_deescalate_to_support as is_incorrect_escalation,
        t.is_declined_escalation_ticket as is_escalation_declined,
        coalesce(t.tags_escalated_from_support, false) as is_escalated_from_support,
        t.tag_escalation_declined_at as escalation_declined_at,
        t.tag_l1_incorrect_level_raise_at as incorrect_escalation_at,
        t.solved_at,
        t.escalation_declined_user_id,
        t.escalation_decline_reason,
        (t.form_name = 'Support Internal requests') as is_internal_help,
        t.is_tagged_customer_escalation as is_customer_escalation,
        t.is_tagged_operational_escalation as is_operational_escalation,
        contains(t.all_tags_aggregated, 'support_dsat_ticket') or t.has_tag_dsat_remediation as is_reviews_dsat_ticket,
        contains(t.all_tags_aggregated, 'transferred_to_') as is_handoff_to_another_team,
        contains(t.all_tags_aggregated, 'involvement_from_') as is_rfi_from_another_team,
        contains(t.all_tags_aggregated, 'escalation_accepted_and_transfered_to_') as is_escalation_accepted_and_transferred,
        contains(t.all_tags_aggregated, 'transferred_to_correct_country') as is_transferred_to_correct_country,
        contains(t.all_tags_aggregated, 'multi_country_l2_ticket') as is_tagged_multi_country
    from int_tickets as t
        left join {{ ref('stg_zendesk_support_deel__groups') }} as g
            on t.first_group_id_ever = g.group_id
        left join int_tickets as follow_up_from
            on
                t.follow_up_from_ticket_id = follow_up_from.ticket_id
                and t.created_at < follow_up_from.created_at + interval '2 weeks' -- filter for followups that are created within two weeks of the previous ticket https://letsdeel.atlassian.net/servicedesk/customer/portal/41/DTSD-2814

),

jira_escalations as (
    select
        jira.*,
        concat(jira.jira_project_key, ' -- ', jira.issue_type) as custom_project_key_issue_type,
        users.zendesk_user_id as first_incorrectly_escalated_zendesk_user_id,
        lower(replace(jira.correct_team, ' ', '_')) as correct_team_formatted,
        coalesce('wrong_team_should_be_' || correct_team_formatted, lower(replace(jira.decline_reason, ' ', '_'))) as incorrect_escalation_reason
    from {{ ref('int_zendesk_support_deel__jira_links') }} as jira
        left join {{ ref('int_deel_employees') }} as users
            on jira.first_incorrectly_escalated_jira_user_id = users.jira_user_id
--     where
--         jira.jira_project_key != 'PF' -- remove Product Feedback jira issues as these aren't linked to the customer support
),

workbench_escalations as (
    select
        wb_links.*,
        lower(replace(wb_links.standardized_team_name, ' ', '_')) as team_name_formatted
    from {{ ref('int_ops_workbench__task_zendesk_tickets') }} as wb_links
        left join tickets as t
            on wb_links.external_zendesk_ticket_id = t.ticket_id
    where wb_links.link_direction = 'zendesk_to_workbench'
    -- when tasks were created from tickets with internal help requests, both tickets were linked which caused duplicate tickets movements.
    -- we use this qualify to remove these duplications and default to the ticket that is NOT internal help
    qualify row_number() over (partition by wb_links.task_id order by t.is_internal_help) = 1
),

gainsight_escalations as (
    select
        *,
        (escalation_rejection_reason is not null) as is_escalation_declined,
        lower(replace(escalation_rejection_reason, '_')) as escalation_decline_reason,
        'L2' as level
    from {{ ref('int_gainsight_call_to_action') }}
    where ticket_id is not null -- only escalations from ZD
),

users as (
    select
        user_id,
        name,
        role
    from {{ ref('int_zendesk_support_deel__users') }}
),

original_tickets as (
    select ticket_id as original_ticket_id
    from tickets
    where
        escalated_from_ticket_id is null
        and transferred_from_ticket_id is null
        and follow_up_from_ticket_id_filtered is null
        and internal_request_original_ticket_id is null
        and ticket_id != '2540275' -- weird case where the escalation seemed to happen before the original ticket?
),
/*
    This CTE combines escalated ZD tickets, transferred ZD tickets and escalated Jira issues.
    This allows us to create a continuous chain of movement, that can happen in any order.
    The Jira issue is always the escalated part of the movement, as the Zendesk ticket is the original part of the movement.
 */

moved_tickets as (
    select
        ticket_id as linked_ticket_id,
        null as escalated_issue_key,
        null as escalated_wb_task_id,
        null as escalated_gainsight_cta_id,
        escalated_from_ticket_id as original_ticket_id,
        'escalation' as movement_type,
        'zendesk' as tool,
        escalator_user_id as movement_author_id
    from tickets
    where escalated_from_ticket_id is not null

    union distinct

    select distinct
        null as linked_ticket_id,
        jira_issue_key as escalated_issue_key,
        null as escalated_wb_task_id,
        null as escalated_gainsight_cta_id,
        ticket_id as original_ticket_id,
        'escalation' as movement_type,
        'jira' as tool,
        null as movement_author_id
    from jira_escalations

    union distinct

    select distinct
        null as linked_ticket_id,
        null as escalated_issue_key,
        task_id as escalated_wb_task_id,
        null as escalated_gainsight_cta_id,
        external_zendesk_ticket_id as original_ticket_id,
        'escalation' as movement_type,
        'workbench' as tool,
        null as movement_author_id
    from workbench_escalations

    union distinct

    select distinct
        null as linked_ticket_id,
        null as escalated_issue_key,
        null as escalated_wb_task_id,
        cta_id as escalated_gainsight_cta_id,
        ticket_id as original_ticket_id,
        'escalation' as movement_type,
        'gainsight' as tool,
        null as movement_author_id
    from gainsight_escalations

    union distinct

    select distinct
        ticket_id as linked_ticket_id,
        null as escalated_issue_key,
        null as escalated_wb_task_id,
        null as escalated_gainsight_cta_id,
        transferred_from_ticket_id as original_ticket_id,
        'transfer' as movement_type,
        'zendesk' as tool,
        null as movement_author_id
    from tickets
    where transferred_from_ticket_id is not null

    union distinct

    select distinct
        ticket_id as linked_ticket_id,
        null as escalated_issue_key,
        null as escalated_wb_task_id,
        null as escalated_gainsight_cta_id,
        follow_up_from_ticket_id_filtered as original_ticket_id,
        'follow_up' as movement_type,
        'zendesk' as tool,
        submitter_id as movement_author_id
    from tickets
    where follow_up_from_ticket_id_filtered is not null

    union distinct

    select distinct
        ticket_id as linked_ticket_id,
        null as escalated_issue_key,
        null as escalated_wb_task_id,
        null as escalated_gainsight_cta_id,
        internal_request_original_ticket_id::numeric as original_ticket_id,
        'internal_help' as movement_type,
        'zendesk' as tool,
        submitter_id as movement_author_id
    from tickets
    where internal_request_original_ticket_id is not null
),

chain as (
    select
        o.original_ticket_id as linked_ticket_id,
        o.original_ticket_id as root_ticket_id,  -- Original ticket starts as itself
        o.original_ticket_id,
        null as escalated_issue_key,
        null as escalated_wb_task_id,
        null as escalated_gainsight_cta_id,
        'original' as chain_type,
        0 as chain_depth,  -- Initial depth is 0 for the original ticket,
        'zendesk' as tool,
        o.original_ticket_id::string as linked_movement_id,
        array_construct(o.original_ticket_id::string) as path_nodes,
        null as movement_author_id
    from original_tickets as o -- Only original tickets, no escalation

    union all

    -- Recursive case - get moved tickets from the previous step
    select
        t.linked_ticket_id,
        ec.root_ticket_id, -- Keep the original ticket ID from the previous step
        t.original_ticket_id,
        t.escalated_issue_key,
        t.escalated_wb_task_id,
        t.escalated_gainsight_cta_id,
        t.movement_type as chain_type,
        ec.chain_depth + 1 as chain_depth, -- Increase the depth for each escalation
        t.tool,
        coalesce(t.linked_ticket_id::string, t.escalated_issue_key::string, t.escalated_wb_task_id::string, t.escalated_gainsight_cta_id::string)
            as linked_movement_id,
        array_cat(ec.path_nodes, array_construct(linked_movement_id)) as path_nodes,
        t.movement_author_id
    from moved_tickets as t
        inner join chain as ec
            on t.original_ticket_id = ec.linked_ticket_id  -- Follow the escalation chain
),

movements as (
    select
        c.root_ticket_id,  -- The ticket with no escalation (root ticket)
        c.chain_type as movement_type,
        c.original_ticket_id,
        o.deel_ai_conversation_id,
        c.movement_author_id, -- we don't yet have a reliable way to get the user doing the transfer
        iff(l.is_escalated_from_support, 'L1', o.first_group_level) as moved_from_level,
        coalesce(o.first_group_subcategory, o.first_group_category) as moved_from_group,
        coalesce(l.created_at, j.jira_link_created_at, w.task_created_at, gs.created_at) as moved_at,
        c.linked_ticket_id,
        c.escalated_issue_key as linked_issue_key,
        c.escalated_wb_task_id as linked_wb_task_id,
        c.escalated_gainsight_cta_id as linked_gainsight_cta_id,
        coalesce(l.first_group_level, gs.level, 'L3') as moved_to_level,
        coalesce(
            l.first_group_subcategory,
            l.first_group_category,
            j.custom_project_key_issue_type,
            w.team_name_formatted,
            iff(c.escalated_gainsight_cta_id is not null, 'customer_success', null) -- escalations to gainsight are always to Customer Success
        ) as moved_to_group,
        'zendesk' as moved_from_tool,
        c.tool as moved_to_tool,
        c.chain_depth,
        c.path_nodes,
        coalesce(
            l.is_escalation_declined, -- new de-escalation macro tags
            l.is_incorrect_escalation, -- old de-escalation macro tags
            j.was_incorrectly_escalated, -- jira de-escalation indicator
            gs.is_escalation_declined, -- gainsight rejection reason is filled
            false
        ) as is_escalation_declined,
        coalesce(
            l.escalation_declined_at, -- new de-escalation macro tags
            l.incorrect_escalation_at, -- old de-escalation macro tags
            j.first_incorrectly_escalated_at, -- jira de-escalation indicator
            gs.updated_at -- proxy for when the CTA was updated to rejected
        ) as escalation_declined_at,
        l.status,
        coalesce(
            j.jira_resolved_at,
            l.solved_at,
            w.task_completed_at,
            gs.closed_at
        ) as linked_movement_solved_at,
        coalesce(
            l.escalation_declined_user_id, -- user ID of the agent who added the declined escalation tag
            j.first_incorrectly_escalated_zendesk_user_id -- ZD user ID that aligns with the Jira user declining the escalation
        ) as escalation_declined_user_id,
        coalesce(
            l.escalation_decline_reason, -- new escalation macro reason
            j.incorrect_escalation_reason, -- jira decline reason from "FOR INCORRECTLY REQUESTED - Where this ticket should have been created?" field
            gs.escalation_decline_reason
        ) as escalation_decline_reason,
        case
            when c.chain_type = 'internal_help'
                then l.support_internal_help_request_type
            when l.is_tagged_multi_country = true
                then 'multi_country'
            when l.is_transferred_to_correct_country = true
                then 'change_country'
            when l.is_operational_escalation = true or l.is_rfi_from_another_team
                then 'rfi'
            when l.is_customer_escalation = true or l.is_handoff_to_another_team
                then 'handoff'
            when w.source_type is not null
                then lower(w.source_type)
            when c.escalated_gainsight_cta_id is not null
                then 'csm_escalation'
            when moved_to_group in ('reviews', 'cx_sm') and l.is_reviews_dsat_ticket
                then 'dsat_remediation'
            else 'unknown'
        end as movement_reason
    from chain as c
        left join tickets as o
            on c.original_ticket_id = o.ticket_id
        left join tickets as l
            on c.linked_ticket_id = l.ticket_id
        left join jira_escalations as j
            on
                c.escalated_issue_key::string = j.jira_issue_key::string
                and c.original_ticket_id = j.ticket_id
        left join workbench_escalations as w
            on
                c.escalated_wb_task_id::string = w.task_id::string
                and c.original_ticket_id = w.external_zendesk_ticket_id
        left join gainsight_escalations as gs
            on
                c.escalated_gainsight_cta_id::string = gs.cta_id::string
                and c.original_ticket_id = gs.ticket_id
),

deescalations as ( -- This CTE creates records for each of the declined escalations. This means when the `escalation_declined` tag is added, the ticket returns to the escalating group/level
    select
        m.root_ticket_id,
        m.linked_ticket_id as original_ticket_id,
        m.linked_issue_key as original_issue_key,
        m.linked_gainsight_cta_id as original_gainsight_cta_id,
        m.original_ticket_id as linked_ticket_id,
        null as linked_issue_key,
        null as linked_wb_task_id,
        null as linked_gainsight_cta_id,
        m.deel_ai_conversation_id,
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
        l.solved_at as linked_movement_solved_at,
        m.escalation_decline_reason as movement_reason,
        m.path_nodes

    from
        movements as m
        left join tickets as l
            -- as this is a deescalation, to get the solved timestamp of the de-escalated ticket, we join on the original ticket as these are flipped in this CTE
            on m.original_ticket_id = l.ticket_id
    where
        m.is_escalation_declined = true and m.movement_type != 'original'
),

joined_movements as (
    select
        root_ticket_id,
        original_ticket_id,
        null as original_issue_key,
        null as original_gainsight_cta_id,
        linked_ticket_id,
        linked_issue_key,
        linked_wb_task_id,
        linked_gainsight_cta_id,
        deel_ai_conversation_id,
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
        linked_movement_solved_at,
        movement_reason,
        path_nodes

    from movements

    union all

    select *
    from deescalations
),

movements_with_flagged_duplicates as (
/*
    This CTE flags movements that happen at the same time (within 3 minutes of eachother)
    This mainly happens when multi country escalations happen and a ticket is created for each country.
    */
    select
        *,
        case
            when
                abs(datediff(minute, lag(moved_at) over (partition by root_ticket_id order by moved_at), moved_at)) <= 3
                and movement_type = lag(movement_type) over (partition by root_ticket_id order by moved_at)
                then true
            when
                abs(datediff(minute, moved_at, lead(moved_at) over (partition by root_ticket_id order by moved_at))) <= 3
                and movement_type = lead(movement_type) over (partition by root_ticket_id order by moved_at)
                then true
            else false
        end as is_duplicate
    from joined_movements
),

movement_end as (
    select
        {{ dbt_utils.generate_surrogate_key(
            [
                'movement.original_ticket_id',
                'movement.linked_ticket_id',
                'movement.linked_issue_key',
                'movement.original_issue_key',
                'movement.linked_wb_task_id',
                'movement.linked_gainsight_cta_id',
                'movement.original_gainsight_cta_id'
            ]
        ) }} as temp_unique_key,
        movement.root_ticket_id,
        movement.original_ticket_id,
        movement.linked_ticket_id,
        movement.linked_movement_solved_at,
        coalesce(min(next_movement.moved_at), movement.linked_movement_solved_at) as movement_ended_at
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
            [
                'joined.original_ticket_id',
                'joined.linked_ticket_id',
                'joined.linked_issue_key',
                'joined.original_issue_key',
                'joined.linked_wb_task_id',
                'joined.linked_gainsight_cta_id',
                'joined.original_gainsight_cta_id'
            ]
        ) }} as unique_key, -- whilst tickets can be deescalated (so original -> new and new -> original), each movement direction should only happen once
        joined.root_ticket_id,
        joined.original_ticket_id as original_ticket_id,
        joined.original_issue_key,
        joined.original_gainsight_cta_id,
        joined.linked_ticket_id as linked_ticket_id,
        joined.linked_issue_key,
        joined.linked_wb_task_id,
        joined.linked_gainsight_cta_id,
        joined.movement_author_id,
        joined.deel_ai_conversation_id,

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
        -- this duplication group indicates when a new set of duplicated movements starts
        conditional_change_event(joined.is_duplicate) over (partition by joined.root_ticket_id order by joined.moved_at) as duplication_group,

        -- Booleans
        joined.is_escalation_declined,
        joined.is_duplicate,

        -- Timestamps
        joined.moved_at,
        ending.movement_ended_at,
        joined.linked_movement_solved_at,

        -- Semi structured data
        joined.path_nodes

    from
        movements_with_flagged_duplicates as joined

        left join movement_end as ending
            on unique_key = ending.temp_unique_key

        left join users as users
            on joined.movement_author_id = users.user_id
)

select *
from final
