-- int_zendesk_support_deel__support_cases.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['zendesk_support']
) }}

-- TODO: move this mapping to ZD gsheet or some other central location
{% set case_type_mapping = {
    'Mobility': 'Immigration & Mobility',
    'L1 Support': 'Customer Experience',
    'GSC': 'Global Service Center',
    'Payroll': 'Payroll Operations',
    'FinTech': 'FinTech Operations',
    'PEO': 'US Payroll & PEO'
} %}

with int_events_history as (
    select *
    from {{ ref('int_zendesk_support_deel__events_history') }}
),

int_tickets as (
    select *
    from {{ ref('int_zendesk_support_deel__tickets') }}
),

int_jira_issues as (
    select *
    from {{ ref('int_jira_deel__issues') }}
),

int_users as (
    select *
    from {{ ref('int_zendesk_support_deel__users') }}
),

int_support_case_metrics as (
    select *
    from {{ ref('int_zendesk_support_deel__support_case_metrics') }}
),

int_deel_ai_conversations as (
    select *
    from {{ ref('int_deel_ai_chat_support_conversations') }}
),

int_payslip_enriched as (
    select
        payroll_event_external_id as payroll_event_id,
        contract_id as employee_contract_id,
        contract_oid as employee_contract_oid,
        worker_email,
        cycle_start_date,
        cycle_end_date,
        payslip_published_at,
        lead(payslip_published_at) over (
            partition by worker_email
            order by payslip_published_at
        ) as next_payslip_published_at
    from
        {{ ref('int_payslip_excl_deelers') }}
    where
        payroll_event_type = 'REGULAR'
        and net_pay > 0
        and payslip_published_at is not null
        and payslip_deleted_at is null
),

jira_assignees as (
    select
        issue_key,
        event_starting_value_raw as jira_assignee_id
    from
        {{ ref('int_jira_deel__events_history') }}
    where
        event_starting_name = 'Assignee'
    group by all
),

ticket_movement_and_linked_ticket_metrics as (
    select
        e.root_ticket_id,
        min(t.ticket_linked_organization_id) as ticket_linked_organization_id,
        min(t.payroll_affected_employee_email) as payroll_affected_employee_email,
        min(e.event_started_at) as zd_ticket_first_created_at,
        max(e.movement_event_solved_at) as max_solved_at,
        booland_agg(e.movement_event_solved_at is not null) as are_all_movements_solved,
        count(
            distinct
            case
                when e.movement_event_solved_at is null and e.movement_event_moved_to_tool = 'zendesk'
                    then e.event_ending_value_raw
            end
        ) as open_zd_tickets,
        count(
            distinct
            case
                when e.movement_event_solved_at is null and e.movement_event_moved_to_tool = 'jira'
                    then e.event_ending_value_raw
            end
        ) as open_jira_issues,
        count(
            distinct
            case
                when e.movement_event_solved_at is null and e.movement_event_moved_to_tool = 'workbench'
                    then e.event_ending_value_raw
            end
        ) as open_wb_tasks,
        count(
            distinct
            case
                when e.movement_event_solved_at is null and e.movement_event_moved_to_tool = 'gainsight'
                    then e.event_ending_value_raw
            end
        ) as open_gs_ctas,
        max(
            case
                when e.movement_event_moved_to_tool = 'jira' and split(e.event_ending_value_raw, '-')[0] = 'PF'
                    then null
                else e.movement_event_solved_at
            end
        ) as solved_excl_pf_issues_at,
        count(case when e.event_category in ('escalation', 'transfer', 'deescalation', 'follow_up') then 1 end) as movements,
        count(case when e.event_category in ('escalation') then 1 end) as escalations,
        count(case when e.event_category in ('follow_up') then 1 end) as follow_ups,
        count(case when e.event_category in ('follow_up') and t.requester_role = 'end-user' then 1 end) as follow_ups_by_end_user,
        count(case when e.event_category in ('transfer') then 1 end) as transfers,
        count(case when e.event_category in ('internal_help') then 1 end) as ih_requests,
        count(distinct e.event_ending_value_raw::string) as distinct_components_involved,
        count(distinct case when e.movement_event_moved_to_tool = 'zendesk' then e.event_ending_value_raw::string end) as distinct_tickets_involved,
        count(distinct case when e.movement_event_moved_to_tool = 'jira' then e.event_ending_value_raw::string end) as distinct_issues_involved,
        count(distinct case when e.movement_event_moved_to_tool = 'workbench' then e.event_ending_value_raw::string end)
            as distinct_wb_tasks_involved,
        count(distinct case when e.movement_event_moved_to_tool = 'gainsight' then e.event_ending_value_raw::string end)
            as distinct_gainsight_ctas_involved,
        max(case when e.event_category_activity_rank_desc = 1 then e.event_ending_value_raw::string end) as last_movement_linked_id,
        max(case when e.event_category_activity_rank_desc = 1 then e.event_ending_value_name end) as last_movement_to_group,
        max(case when e.event_category_activity_rank_desc = 1 then e.movement_event_moved_to_tool end) as last_movement_to_tool,
        max(case when e.event_category_activity_rank_desc = 1 then coalesce(t.last_group_category_ever, ji.group_category, 'N/A') end)
            as last_group_category,
        array_agg(distinct case when e.movement_event_moved_to_tool = 'zendesk' then e.event_ending_value_raw::string end) as ticket_ids,
        array_agg(distinct case when e.movement_event_moved_to_tool = 'jira' then e.event_ending_value_raw::string end) as issue_keys,
        listagg(e.event_ending_value_name, ', ') within group (order by e.event_started_at) as groups_list,
        listagg(distinct t.via_channel, ', ') as channel_list,
        count(t.agent_csat_score) as csats_submitted,
        count(case when t.agent_csat_score < 3 then t.ticket_id end) as negative_csats_submitted,
        sum(t.agent_csat_score) as csat_total_score,
        count(t.agent_aisat_score) as agent_aisats_submitted,
        count(case when t.agent_aisat_score < 3 then t.ticket_id end) as negative_agent_aisats_submitted,
        sum(t.agent_aisat_score) as agent_aisat_total_score,
        count(t.ai_aisat_score) as ai_aisats_submitted,
        count(case when t.ai_aisat_score < 3 then t.ticket_id end) as negative_ai_aisats_submitted,
        sum(t.ai_aisat_score) as ai_aisat_total_score,
        sum(t.ticket_aisat_count) as aisats_submitted,
        negative_agent_aisats_submitted + negative_ai_aisats_submitted as negative_aisats_submitted,
        sum(t.total_final_aisat_score) as aisat_total_score,
        sum(t.number_of_public_comments) as number_of_public_comments,
        sum(t.number_of_agent_public_comments) as number_of_agent_public_comments,
        sum(t.number_of_requester_public_comments) as number_of_requester_public_comments,
        sum(t.number_of_internal_comments) as number_of_internal_comments,
        sum(t.number_of_agent_internal_comments) as number_of_agent_internal_comments,
        sum(t.number_of_requester_internal_comments) as number_of_requester_internal_comments,
        sum(ji.number_of_comments) as jira_number_of_agent_internal_comments
    from
        int_events_history as e
        left join int_tickets as t
            on e.event_ending_value_raw::string = t.ticket_id::string
        left join int_jira_issues as ji
            on e.event_ending_value_raw::string = ji.issue_key::string

    where e.is_movement_event_category = true

    group by all
),

other_ticket_metrics as (
    select
        zd_events.root_ticket_id,
        min(zd_events.event_started_at) as created_at,
        boolor_agg(zd_events.event_category = 'ai_chat') as has_ai_chat,
        count(distinct case when zd_events.event_category = 'assign' then zd_events.event_starting_value_raw end) as distinct_zd_agents,
        count(
            distinct case
                when zd_events.event_category = 'assign' and zd_events.root_ticket_id = zd_events.ticket_id then zd_events.event_starting_value_raw
            end
        ) as distinct_zd_agents_root_ticket,
        count(
            distinct case
                when zd_events.event_category = 'assign' and zd_events.root_ticket_id != zd_events.ticket_id then zd_events.event_starting_value_raw
            end
        ) as distinct_zd_agents_escalated_tickets,
        count(distinct j.jira_assignee_id) as distinct_jira_agents,
        sum(case when zd_events.event_starting_value_name = 'pending' then zd_events.event_duration_in_seconds end) as pending_calendar_seconds,
        sum(case when zd_events.event_starting_value_name = 'pending' then zd_events.event_duration_in_business_seconds end)
            as pending_business_seconds,
        count(case when zd_events.cx_volume_type = 'reopened_by_end_user' then 1 end) as reopenings_by_end_user,
        count(case when zd_events.cx_volume_type = 'opened_from_hold' then 1 end) as openings_from_hold

    from
        int_events_history as zd_events
        left join jira_assignees as j
            on zd_events.event_ending_value_raw = j.issue_key

    group by all
),

final as (
    select

        -- IDs
        tm.root_ticket_id,
        root_ticket.deel_ai_conversation_id,
        tm.last_movement_linked_id,
        root_ticket.requester_id,
        coalesce(root_ticket.ticket_linked_organization_id, tm.ticket_linked_organization_id) as organization_id,
        coalesce(root_ticket.affected_employee_contract_id, paywkr.employee_contract_id, paycl.employee_contract_id) as employee_contract_id,
        coalesce(root_ticket.payroll_event_id, paywkr.payroll_event_id, paycl.payroll_event_id) as payroll_event_id,

        -- Strings
        tm.groups_list,
        tm.channel_list,
        tm.last_movement_to_tool,
        tm.last_movement_to_group,
        tm.last_group_category,
        root_ticket.first_group_category_ever as initial_group_category,
        root_ticket.via_channel,
        root_ticket.via_channel_category,
        root_ticket.zd_rc_0 as root_cause_support,
        root_ticket.zd_rc_0_domain as domain,
        root_ticket.zd_rc_0_product_team as product_team, --will update name later
        root_ticket.zd_rc_0_product_vertical as product_vertical,
        root_ticket.zd_rc_0_business_unit as business_unit,
        root_ticket.zd_rc_0_primary_product_code as primary_product_code,
        coalesce(deel_ai.profile_type, requester.profile_type) as profile_type,
        coalesce(deel_ai.worker_type, requester.worker_type) as worker_type,
        coalesce(deel_ai.user_email, requester.email) as requester_email,
        last_ticket.status as last_ticket_status,
        last_issue.status_category as last_issue_status,
        case
            when tm.are_all_movements_solved
                then 'closed_by_agent'
            when tm.open_jira_issues > 0
                then 'open_in_jira'
            when tm.open_wb_tasks > 0
                then 'open_in_wb'
            when tm.open_gs_ctas > 0
                then 'open_in_gs'
            when tm.open_zd_tickets > 0
                then 'open_in_zd'
        end as support_case_status,
        case
            when tm.last_group_category = 'Mobility' and root_ticket.zd_rc_0_domain != 'Mobility'
                then 'Other Mobility'
            {% for group_category, case_type in case_type_mapping.items() %}
                when tm.last_group_category = '{{ group_category }}'
                    then '{{ case_type }}'
            {% endfor %}
            else tm.last_group_category
        end as case_type,
        root_ticket.ds_zd_rc_summary_1 as ai_ticket_issue_summary, -- zendesk ticket summary
        root_ticket.ds_zd_rc_itemised_1 as ai_ticket_issue_itemised, -- zendesk ticket itemised
        root_ticket.first_ticket_comment,
        coalesce(
            iff(contains(root_ticket.all_tags_aggregated, 'immigration_experience__case_management'), 'immigration_experience_case_management', null),
            root_ticket.entry_point
        ) as entry_point,
        case
            when deel_ai.profile_type is not null
                then 'deel_inbox' -- if the profile type comes from Deel AI then it is more reliable and we know which account it comes from
            else 'zendesk'
        end as requester_profile_source,
        case
            when requester_profile_source = 'deel_inbox'
                then 'deel_inbox'
            else requester.profile_type_logic
        end as requester_profile_type_logic,

        -- Numerics
        tm.movements,
        tm.escalations,
        tm.follow_ups,
        tm.follow_ups_by_end_user,
        tm.transfers,
        tm.ih_requests,
        tm.distinct_tickets_involved,
        tm.distinct_issues_involved,
        tm.distinct_wb_tasks_involved,
        tm.distinct_gainsight_ctas_involved,
        tm.distinct_components_involved,
        tm.csats_submitted,
        tm.negative_csats_submitted,
        tm.csat_total_score::int as csat_total_score,
        tm.agent_aisats_submitted,
        tm.negative_agent_aisats_submitted,
        tm.agent_aisat_total_score,
        tm.ai_aisats_submitted,
        tm.negative_ai_aisats_submitted,
        tm.ai_aisat_total_score,
        tm.aisats_submitted,
        tm.negative_aisats_submitted,
        tm.aisat_total_score,
        metrics.first_reply_time_business_seconds,
        metrics.first_reply_time_calendar_seconds,
        metrics.processing_time_business_seconds,
        metrics.processing_time_calendar_seconds,
        metrics.time_to_close_business_seconds,
        metrics.time_to_close_calendar_seconds,
        metrics.total_next_reply_time_business_seconds,
        metrics.total_next_reply_time_calendar_seconds,
        om.pending_calendar_seconds,
        om.pending_business_seconds,
        metrics.next_reply_time_instances,
        om.distinct_zd_agents,
        om.distinct_jira_agents,
        -- TODO: update the below to take a distinct count of all agents. Not worried about this at the moment as agents rarely work across both Jira and ZD
        coalesce(om.distinct_zd_agents, 0) + coalesce(om.distinct_jira_agents, 0) as distinct_agents,
        coalesce(om.distinct_zd_agents_root_ticket, 0) as distinct_agents_root_ticket,
        coalesce(om.distinct_zd_agents_escalated_tickets, 0) + coalesce(om.distinct_jira_agents, 0) as distinct_agents_escalated_tickets,

        tm.open_zd_tickets,
        tm.open_jira_issues,
        tm.open_wb_tasks,
        tm.open_gs_ctas,

        deel_ai.conversation_ai_cost_usd,
        om.reopenings_by_end_user,
        om.openings_from_hold,

        tm.number_of_public_comments,
        tm.number_of_agent_public_comments,
        tm.number_of_requester_public_comments,
        tm.number_of_internal_comments,
        tm.number_of_agent_internal_comments,
        tm.number_of_requester_internal_comments,
        tm.jira_number_of_agent_internal_comments,

        root_ticket.length_first_ticket_comment,

        case
            when requester_profile_source = 'deel_inbox'
                then 1
            else requester.count_profile_types
        end as requester_profile_type_count,

        -- Booleans
        (root_ticket.deel_ai_conversation_id is not null or om.has_ai_chat) as is_linked_in_deel_inbox, -- including this OR here as there are tickets where the deel conversation ID is unlinked from the ticket. In these cases we should fall back on the AI flag as these should alll be in inbox
        om.has_ai_chat as was_started_in_ai, -- worth noting that we can't include 'deel conversation id is not null' logic due to weird casees where conversation ID is removed eg  https://letsdeel.zendesk.com/agent/tickets/5353629/events
        coalesce(
            root_ticket.first_group_category_ever = 'L1 Support'
            and tm.last_group_category = 'L1 Support',
            false
        ) as is_fully_handled_by_l1,
        (root_ticket.outbound_inbound = 'outbound_ticket') as is_outbound,
        tm.are_all_movements_solved,

        -- Timestamps
        om.created_at,
        iff(tm.are_all_movements_solved, tm.max_solved_at, null) as solved_at,
        tm.solved_excl_pf_issues_at,
        iff(om.has_ai_chat, tm.zd_ticket_first_created_at, null) as escalated_to_zd_at,
        iff(om.has_ai_chat, tm.zd_ticket_first_created_at, om.created_at) as agent_support_started_at,
        iff(om.has_ai_chat, om.created_at, null) as ai_support_started_at,
        escalated_to_zd_at as ai_support_closed_at,

        -- Semi structured data
        tm.ticket_ids,
        tm.issue_keys

    from
        ticket_movement_and_linked_ticket_metrics as tm

        left join other_ticket_metrics as om
            on tm.root_ticket_id = om.root_ticket_id

        left join int_tickets as root_ticket
            on tm.root_ticket_id = root_ticket.ticket_id

        left join int_tickets as last_ticket
            on tm.last_movement_linked_id = last_ticket.ticket_id::string

        left join int_jira_issues as last_issue
            on tm.last_movement_linked_id = last_issue.issue_key

        left join int_users as requester
            on root_ticket.requester_id = requester.user_id

        left join int_support_case_metrics as metrics
            on tm.root_ticket_id = metrics.root_ticket_id

        left join int_deel_ai_conversations as deel_ai
            on root_ticket.deel_ai_conversation_id = deel_ai.conversation_id

        left join int_payslip_enriched as paywkr -- join to get workers payroll_event_id when its missing
            on
                om.created_at >= paywkr.payslip_published_at
                and om.created_at < coalesce(paywkr.next_payslip_published_at, current_date)
                and requester.email = paywkr.worker_email
                --and tm.last_group_category = 'Payroll'
                and root_ticket.payroll_event_id is null
        left join int_payslip_enriched as paycl  -- join to get clients payroll_event_id when its missing
            on
                om.created_at >= paycl.payslip_published_at
                and om.created_at < coalesce(paycl.next_payslip_published_at, current_date)
                and tm.payroll_affected_employee_email = paycl.worker_email
                --and tm.last_group_category = 'Payroll'
                and root_ticket.payroll_event_id is null

    where
        root_ticket.exclude_from_analytics = false
        and root_ticket.via_channel_category != 'internal'
)

select *
from final
