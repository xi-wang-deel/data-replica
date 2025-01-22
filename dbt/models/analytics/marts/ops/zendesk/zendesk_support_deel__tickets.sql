--zendesk_support_deel__tickets

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'zendesk',
    tags = ['zendesk_support']
) }}

with zd_tickets as (
    select *
    from {{ ref('int_zendesk_support_deel__tickets') }}
),

zd_users as (
    select *
    from {{ ref('int_zendesk_support_deel__users') }}
),

zd_jira_links as (
    select
        *,
        iff(team_owning_the_request is not null, rank() over (partition by ticket_id order by jira_link_updated_at asc), null) as team_owner_order_asc
    from {{ ref('int_zendesk_support_deel__jira_links') }}
),

comments_aggregated as (
    select *
    from {{ ref('int_zendesk_support_deel__ticket_comments_aggregated') }}
),

ticket_metrics as (
    select *
    from {{ ref('int_zendesk_support_deel__ticket_metrics') }}
),

events_history as (
    select *
    from {{ ref('int_zendesk_support_deel__events_history') }}
),

ticket_movements as ( -- CTE to get the movement events and rename them for readability in this model
    select
        ticket_id as root_ticket_id,
        event_starting_value_raw::string as original_ticket_id,
        event_ending_value_raw::string as linked_ticket_id,
        ticket_id::string = event_starting_value_raw::string as is_movement_from_root,
        event_started_at as moved_at,
        event_category as movement_type,
        event_starting_value_name as moved_from_group,
        event_ending_value_name as moved_to_group,
        event_starting_name as moved_from_level,
        event_ending_name as moved_to_level,
        movement_event_moved_to_tool as moved_to_tool,
        movement_event_moved_from_tool as moved_from_tool
    from
        events_history
    where
        event_category in ('escalation', 'deescalation')
),

successful_calls as (
    select ticket_id
    from {{ ref('int_zendesk_support_deel__calls_metrics') }}
    group by 1
),

calcom_bookings as (
    select
        zendesk_ticket_id,
        min(started_at) as first_booking_started_at,
        max(started_at) as last_booking_started_at
    from {{ ref('int_calcom_bookings') }}
    where lower(status) not in ('cancelled', 'rejected')
    group by 1
),

movements_from_original as ( -- this captures all tickets that started a movement (eg. the original ticket of an escalation) and aggregates
    select
        original_ticket_id::string as original_ticket_id,
        root_ticket_id as orig_root_ticket_id,
        min(moved_at) as first_escalated_at,
        count_if(movement_type = 'escalation') as direct_escalations_from_ticket,
        count_if(movement_type = 'deescalation') as direct_deescalations_from_ticket,
        count_if(movement_type = 'escalation' and moved_to_tool = 'jira') as direct_jira_escalations_from_ticket,
        count_if(movement_type = 'escalation' and moved_to_tool = 'zendesk') as direct_zendesk_escalations_from_ticket,
        max_by(moved_to_group, moved_at) as last_escalated_to_group,
        max_by(moved_to_level, moved_at) as last_escalated_to_level,
        listagg(distinct moved_to_group, ', ') as escalated_to_group_list
    from ticket_movements
    where
        moved_from_tool = 'zendesk' --filter out jira tickets as these cannot be joined
    group by all
),

movements_to_linked as ( -- this captures all the tickets at the end of a movement (ie. the destination ticket of an escalation)
    select
        linked_ticket_id,
        root_ticket_id as linked_root_ticket_id,
        min_by(moved_from_level, case when movement_type = 'escalation' then moved_at end) as escalated_from_level,
        min_by(moved_from_group, case when movement_type = 'escalation' then moved_at end) as escalated_from_group,
        boolor_agg(movement_type = 'escalation') as is_this_an_escalated_ticket,
        count_if(movement_type = 'deescalation') as incorrect_escalations_from_this_ticket,
        count_if(movement_type = 'deescalation' and moved_from_tool = 'zendesk') as incorrect_zd_escalations_from_this_ticket,
        count_if(movement_type = 'deescalation' and moved_from_tool = 'jira') as incorrect_jira_escalations_from_this_ticket
    from ticket_movements
    where
        moved_to_tool = 'zendesk' --filter out jira tickets as these cannot be joined
    group by 1,2
),

zd_jira_datapoints as (
    select
        jl.ticket_id,
        min(iff(jl.team_owning_the_request is not null and jl.team_owner_order_asc = 1, jl.team_owning_the_request, null)) as team_owning_the_request,
        sum(case when jl.status_category != 'Done' then 1 else 0 end) as zd_has_active_jira_issues,
        max(case when jl.was_incorrectly_escalated = 'true' then jl.was_incorrectly_escalated end) as was_incorrectly_escalated,
        max(case when jl.issue_type in ('ENG - Escalations', 'Payments Operations - Escalations') then true end) as has_jira_l4_escalation

    from
        zd_jira_links as jl
    group by 1
),

count_reopens as (
    select
        ticket_id,
        count(*) as times_reopened
    from events_history
    where is_cx_volume = true and event_category = 'status'
    group by 1
    having times_reopened > 0
),

ticket_assignments as (
    select
        ticket_id,
        count_if(event_category = 'assign') as assignments,
        count(distinct case when event_category = 'assign' then event_starting_value_raw end) as distinct_assignees,
        count_if(event_category = 'handling') as handlings
    from
        events_history
    group by 1
),

internal_help_tickets as ( -- CTE to aggregate information about the type of internal help requested on the original ticket
    select distinct
        internal_request_original_ticket_id,
        count_if(support_internal_help_request_type = 'assistance_request')
            over (partition by internal_request_original_ticket_id) as internal_help_assistance_requests,
        count_if(support_internal_help_request_type = 'transfer_approval')
            over (partition by internal_request_original_ticket_id) as internal_help_transfer_approvals,
        count_if(support_internal_help_request_type = 'escalation')
            over (partition by internal_request_original_ticket_id) as internal_help_escalations,
        first_value(support_internal_help_request_type)
            over (partition by internal_request_original_ticket_id order by created_at desc) as latest_support_internal_help_request_type,
        boolor_agg(form_name = 'Support Internal requests')
            over (partition by internal_request_original_ticket_id) as was_internal_help_requested_on_this_ticket

    from zd_tickets
),

first_ever_assignee as (
    select
        eh.ticket_id,
        u.name as first_assignee_name,
        u.user_id as first_assignee_id,
        u.support_team_lead as first_assignee_support_team_lead,
        u.pod_affiliation as first_assignee_pod_affiliation,
        u.user_age as first_assignee_age,
        u.agent_cohort as first_assignee_cohort,
        u.agent_cohort_starting_flag as first_assignee_cohort_starting_flag
    --         events_history.event_started_at as initially_assigned_at
    from events_history as eh
        left join zd_users as u
            on u.user_id = try_cast(eh.event_starting_value_raw as integer)
    where
        eh.event_category = 'assign'
        and u.role in ('agent')
    qualify row_number() over (partition by eh.ticket_id order by eh.event_started_at asc) = 1
),

requester_previous_ticket as (
    select
        t.ticket_id,
        t.created_at,
        t.has_autoclosed_tag,
        lag(t.ticket_id) over (partition by t.requester_id order by t.created_at asc) as requester_previous_ticket_id,
        lag(t.created_at) over (partition by t.requester_id order by t.created_at asc) as requester_previous_ticket_created_at,
        lag(t.has_autoclosed_tag) over (partition by t.requester_id order by t.created_at asc) as requester_previous_ticket_has_autoclosed_tag,
        lag(t.recipient_email) over (partition by t.requester_id order by t.created_at asc) as requester_previous_ticket_recipient_email
    from
        zd_tickets as t
)

select

    -- IDs
    t.ticket_id,
    t.assignee_id,
    t.brand_id,
    t.brand_name,
    t.external_id,
    t.forum_topic_id,
    t.group_id,
    t.organization_id,
    t.problem_id,
    t.requester_id,
    t.submitter_id,
    first_assignee.first_assignee_id,
    t.ticket_form_id,
    t.via_source_from_id,
    t.sunshine_user_id,
    t.sunshine_conversation_id,
    --     t.ex_escalated_ticket_id,
    t.escalated_from_ticket_id,
    --     t.fin_crime_escalated_ticket_id,
    --     t.payroll_escalated_ticket_id,
    --     t.legal_escalated_ticket_id,
    --     t.mobility_escalated_ticket_id,
    --     t.global_payroll_escalated_ticket_id,
    t.escalated_side_ticket_id,
    t.escalator_user_id,
    t.side_ticket_id,
    t.deel_ai_conversation_id,
    t.zowie_conversation_id,
    t.quote_contract_id,
    t.internal_request_original_ticket_id,
    t.csat_owner_agent_id,
    t.first_proactive_call_assignee_id,
    rpt.requester_previous_ticket_id,
    coalesce(movements_from_orig.orig_root_ticket_id, movements_to_linked.linked_root_ticket_id, t.ticket_id) as root_ticket_id,
    coalesce(req.profile_organization_id, t.ticket_linked_organization_id) as deel_organization_id,

    -- Strings
    t.created_date_category,
    t.created_half_interval,
    t.description,
    t.priority,
    t.recipient_email,
    t.type,
    t.url,
    t.via_channel,
    t.via_channel_category,
    t.relationship_to_source,
    t.status,
    t.subject,
    t.form_name,
    t.first_ever_form_name,
    t.root_cause_employee_experience,
    t.user_role_in_admin,
    t.via_source_from_title,
    t.issue_type,
    t.manual_kyc_root_cause,
    t.requester_country,
    t.new_kyc_request_root_cause,
    t.employee_country,
    t.support_internal_help_request_type,
    t.opening_team_identity,
    t.what_is_your_request_or_inquiry_related_to,
    t.what_is_the_target_pod,
    t.why_did_the_user_reach_out,
    t.internal_help_reason,
    t.core_ops_program,
    t.timezone,
    t.pod_priority_case,
    t.all_tags_aggregated,
    t.handoff_destination,
    --     t.platform_internally_escalated_to,
    t.first_group_ever,
    t.first_group_category_ever,
    t.second_group_ever,
    t.last_group_ever,
    t.last_group_category_ever,
    t.escalated_ticket_last_group_ever,
    t.last_group_ever_incl_escalated_ticket,
    t.zd_profile_type,
    t.admin_tag,
    t.sf_tier,
    t.sf_team_size,
    t.first_solver_name,
    t.why_sla_missed,
    t.how_easy_difficult_was_this_to_handle,
    t.agent_feedback,
    t.is_there_a_relevant_open_deel_article,
    t.is_the_relevant_information_available_in_open_deel,
    t.would_you_suggest_adding_it_in_open_deel,
    t.link_to_open_deel_article_used,
    t.was_screen_sharing_used,
    t.destination_country,
    t.incident_type,
    t.has_manager_reviewed,
    t.is_this_a_long_process,
    t.reason_for_incident_and_action,
    t.incident_comment,
    t.what_action_is_required_from_payroll,
    t.choose_the_stakeholder,
    t.ai_sentiment,
    t.ai_sentiment_reasoning,
    t.ai_summary,
    t.reason_for_fast_lane,
    t.proactive_call_rejection_reason,
    t.proactive_call_rejection_reason_other,
    t.vensure_issue_reporter_name_and_department,
    t.vensure_escalation_topic,
    t.vensure_issue_urgency,
    t.manual_long_process_category,
    t.credit_control_reason,
    t.long_process_tracker_status,
    t.long_process_workbench_tracker_value,
    t.hofy_product_area,
    t.g2n_was_the_variance_report_used,
    t.g2n_why_do_we_still_need_to_escalate,
    t.g2n_what_was_the_reason_provided,
    t.g2n_have_you_been_overpaid_or_underpaid,
    t.escalation_decline_reason,

    t.first_proactive_call_assignee_name,
    feedback_agent.name as agent_filling_ticket_name,
    feedback_agent.support_team_lead as agent_filling_ticket_team,
    feedback_agent.pod_affiliation as agent_filling_ticket_pod,
    incident_agent.name as agent_assigned_atm_incident_raised,
    incident_agent.support_team_lead as team_assigned_atm_incident_raised,
    incident_agent.pod_affiliation as pod_agent_assigned_atm_incident_raised,
    first_assignee.first_assignee_name,
    first_assignee.first_assignee_support_team_lead,
    first_assignee.first_assignee_pod_affiliation,
    escalator.name as escalator_name,
    escalator.support_team_lead as escalator_team_lead,
    escalator.pod_affiliation as escalator_pod,
    iff(t.created_at > escalator.agent_cohort_starting_flag, true, false) as escalator_cohort_flag,
    submitter.name as submitter_name,
    submitter.role as submitter_role,
    iff(submitter.role = 'agent', true, false) as is_submitter_agent,
    iff(submitter.role = 'admin', true, false) as is_submitter_admin,
    iff(submitter.role in ('agent', 'admin'), true, false) as is_submitter_deel,
    iff(
        (is_submitter_agent = true or is_submitter_admin) --submitter is a DEEL Member
        and t.recipient_email is not null -- Recipient must be a user to classify API-created tickets
        and coalesce(t.tags_escalated_from_support, false) = false, -- for L2 API created tickets No escalation tag  are outbound, otherwise inbound escalated tickets
        'outbound', 'inbound'
    ) as inbound_or_outbound,
    submitter.email as submitter_email,
    iff(submitter.email like '%@deel.com%', 'internal', 'customer') as submitter_category,
    submitter.support_team_lead as submitter_team_lead,
    submitter.pod_affiliation as submitter_pod,

    t.deel_advance_decision,
    t.poa_decision,
    t.eor_quote_decision,
    t.product_area,
    t.request_type,
    rci.last_chat_load_root_cause, --to be deleted
    rci.root_cause_team, -- to be deleted
    coalesce(
        t.custom_domain,
        iff(rci.root_cause_domain_mapping = 'Payroll Calulations', 'Payroll Calculations', rci.root_cause_domain_mapping)
    ) as custom_domain,
    coalesce(t.custom_product_team, rci.domain_product_team_mapping) as domain_product_team_mapping,
    rci.program_mapping,--to be deleted
    coalesce(t.custom_root_cause_support, original_ticket.custom_root_cause_support) as custom_root_cause_support,
    escalated_ticket.status as escalated_side_ticket_status,
    escalated_ticket.priority as escalated_side_ticket_priority,
    escalated_assignee.name as escalated_ticket_assignee,
    metric.agent_work_time_sla_name,
    metric.requester_wait_time_sla_name,
    metric.first_reply_time_sla_name,
    metric.next_reply_time_sla_name,
    metric.periodic_update_time_sla_name,
    metric.resolution_time_sla_name,
    escalated_from.handoff_destination as escalated_ticket_handoffed_to,
    escalated_from.priority as ticket_escalated_from_priority,
    rpt.requester_previous_ticket_recipient_email,
    case
        when t.form_name = 'Support Internal requests' and submitter.role = 'agent'
            then submitter.support_team_lead
    end as internal_help_requester_team_lead,
    case
        when t.form_name = 'Support Internal requests' and submitter.role = 'agent'
            then submitter.pod_affiliation
    end as internal_help_requester_pod,
    case
        when
            t.has_autoclosed_tag = false
            and (t.custom_root_cause_support != 'other__random/spam__random/spam' or t.custom_root_cause_support is null)
            and t.last_group_category_ever in ('L1 Support', 'L2 Support')
            and t.is_cx_escalated is null
            and t.form_name != 'Support Internal requests' -- filter out internal help tickets
            then 'L1'
        when
            t.has_autoclosed_tag = false
            and inbound_or_outbound = 'inbound' -- is inbound by default
            and (t.custom_root_cause_support != 'other__random/spam__random/spam' or t.custom_root_cause_support is null)
            and t.last_group_category_ever not in ('L1 Support', 'L2 Support')
            and t.tags_escalated_from_support = true
            then 'L2'
    end as ticket_absorbed_by,

    -- New escalation metrics
    coalesce(movements_from_orig.direct_escalations_from_ticket, 0) as direct_escalations,
    coalesce(movements_from_orig.direct_jira_escalations_from_ticket, 0) as direct_jira_escalations,
    coalesce(movements_from_orig.direct_zendesk_escalations_from_ticket, 0) as direct_zd_escalations,
    coalesce(movements_from_orig.direct_deescalations_from_ticket, 0) as direct_deescalations,
    (t.ticket_id = root_ticket_id) as is_root_ticket,
    coalesce((movements_to_linked.escalated_from_level = 'L1'), 0) as is_this_an_escalated_ticket_from_l1,
    coalesce(movements_to_linked.is_this_an_escalated_ticket, false) as is_this_an_escalated_ticket,
    (direct_deescalations > 0) as is_incorrectly_escalated_ticket,

    movements_from_orig.last_escalated_to_group,
    movements_from_orig.last_escalated_to_level,
    movements_from_orig.escalated_to_group_list,
    movements_to_linked.escalated_from_group,
    movements_to_linked.escalated_from_level,
    coalesce(movements_to_linked.incorrect_escalations_from_this_ticket, 0) as incorrect_escalations_from_this_ticket,
    coalesce(movements_to_linked.incorrect_zd_escalations_from_this_ticket, 0) as incorrect_zd_escalations_from_this_ticket,
    coalesce(movements_to_linked.incorrect_jira_escalations_from_this_ticket, 0) as incorrect_jira_escalations_from_this_ticket,
    (
        contains(t.all_tags_aggregated, 'support_ticket') -- will replace this with a boolean once currently active tag is fixed
        and t.exclude_from_analytics = false
        and coalesce(req.agent_department, '') != 'COGS - Customer Support'
        and t.has_autoclosed_tag = false
        and t.form_name != 'Support Internal requests'
    ) as is_l1_customer_support_ticket,
    case
        when is_l1_customer_support_ticket = true and direct_escalations = 0
            then 'L1'
        when is_l1_customer_support_ticket = true
            then movements_from_orig.last_escalated_to_level
    end as absorbed_by_level,
    case
        when is_l1_customer_support_ticket = true and direct_escalations = 0
            then 'L1'
        when is_l1_customer_support_ticket = true
            then movements_from_orig.last_escalated_to_group
    end as absorbed_by_group,

    -- Numerics
    t.advance_amount,
    escalator.user_age as escalator_age,
    first_assignee.first_assignee_age,
    t.time_from_created_to_now_business_hours,
    t.time_from_created_to_now_hours,
    t.ai_sentiment_comment_count,
    tsd.hold_status_duration_hours,
    reopens.times_reopened,
    comments.number_of_public_comments,
    comments.number_of_agent_public_comments,
    comments.number_of_requester_public_comments,
    comments.number_of_internal_comments,
    comments.number_of_agent_internal_comments,
    comments.number_of_requester_internal_comments,
    comments.number_of_hrx_public_comments,
    metric.agent_work_time_sla_instances,
    metric.requester_wait_time_sla_instances,
    metric.first_reply_time_sla_instances,
    metric.next_reply_time_sla_instances,
    metric.periodic_update_time_sla_instances,
    metric.resolution_time_sla_instances,
    metric.agent_work_time_sla_breaches,
    metric.requester_wait_time_sla_breaches,
    metric.first_reply_time_sla_breaches,
    metric.next_reply_time_sla_breaches,
    metric.periodic_update_time_sla_breaches,
    metric.resolution_time_sla_breaches,
    metric.first_reply_time_business_seconds,
    metric.first_reply_time_calendar_seconds,
    metric.resolution_time_business_seconds,
    metric.resolution_time_calendar_seconds,
    metric.requester_wait_time_business_seconds,
    metric.requester_wait_time_calendar_seconds,
    metric.avg_next_reply_time_business_seconds,
    metric.avg_next_reply_time_calendar_seconds,
    metric.agent_work_time_business_seconds,
    metric.agent_work_time_calendar_seconds,
    metric.avg_periodic_update_time_business_seconds,
    metric.avg_periodic_update_time_calendar_seconds,
    metric.first_reply_time_sla_target_in_minutes,
    metric.resolution_time_sla_target_in_minutes,
    metric.requester_wait_time_sla_target_in_minutes,
    metric.next_reply_time_sla_target_in_minutes,
    metric.agent_work_time_sla_target_in_minutes,
    metric.periodic_update_time_sla_target_in_minutes,
    t.num_days_flagged_by_falcon,
    coalesce(internal_help.internal_help_assistance_requests, 0) as internal_help_assistance_requests_on_this_ticket,
    coalesce(internal_help.internal_help_transfer_approvals, 0) as internal_help_transfer_approvals_on_this_ticket,
    coalesce(internal_help.internal_help_escalations, 0) as internal_help_escalations_on_this_ticket,
    t.seconds_spent_on_last_ticket_update,
    t.total_seconds_spent_on_ticket,
    {{ datediff_seconds_excluding_weekends('t.first_assigned_at', 'comments.first_agent_public_comment_created_at') }}
        as speed_of_answer_business_seconds,
    datediff('second', t.first_assigned_at, comments.first_agent_public_comment_created_at) as speed_of_answer_calendar_seconds,
    coalesce(assignments.assignments, 0) as assignments,
    coalesce(assignments.distinct_assignees, 0) as distinct_assignees,
    coalesce(assignments.handlings, 0) as handlings,

    -- Booleans
    t.brand_is_active,
    t.brand_is_default,
    t.tag_poa,
    t.tag_advance,
    t.tag_eor_quote,
    t.tag_eor_amendment,
    t.tag_eor_quote_and_amendment,
    t.tags_to_exclude_for_cx,
    t.tags_non_responsive,
    t.tags_escalated_from_support,
    t.tags_deescalate_to_support,
    t.tags_tier_1,
    t.tags_tier_2,
    t.tags_strategic,
    t.tags_admin_vip,
    t.tags_admin_reduced_trust,
    t.tags_client_profiletype,
    t.tags_employee_profiletype,
    t.tags_contractor_profiletype,
    t.is_tagged_email_ticket,
    t.is_tagged_support_ticket,
    t.is_allow_channelback,
    t.has_incidents,
    t.is_public,
    t.is_jira_active,
    t.is_norah,
    t.is_norah_spam,
    t.is_csm_email,
    t.is_slack_norah,
    t.is_cx_escalated,
    t.is_cx_escalated_to_fincrime,
    t.is_cx_escalated_to_fintech,
    t.is_cx_escalated_to_ex,
    t.is_cx_escalated_to_external_teams,
    t.is_cx_escalated_to_sales,
    t.is_cx_escalated_to_csm,
    t.is_cx_escalated_to_payroll,
    t.is_cx_escalated_to_techops,
    t.is_cx_escalated_to_jira,
    t.is_cx_escalated_to_dlocal,
    t.is_cx_escalated_to_mobility,
    t.is_isaac,
    t.is_layla,
    t.is_client_pod,
    t.is_core_pod,
    t.is_country_pod,
    t.is_reviews_pod,
    t.is_long_hold_exit,
    t.is_reopened_by_jira_update,
    t.has_tag_client_churn_risk,
    t.has_tag_csm_to_call_client_or_request_to_call_client,
    t.has_tag_upset_client,
    t.has_tag_reviews_no_response_from_user,
    t.has_tag_dsat_no_involvement,
    t.has_tag_dsat_remediation,
    t.has_tag_country_l2_escalated,
    t.has_tag_l1_escalated_to_l2_support,
    t.is_fastlane_approved,
    t.is_fastlane_declined,
    t.tags_l2_misescalated,
    t.tags_l2_confirmed,
    t.tags_frt_is_breached,
    t.ticket_linked_organization_id,
    t.is_paygroup_tag_in_admin,
    t.tags_escalated_to_phone_support,
    t.tags_2fa_call_back,
    t.tags_enterprise,
    t.ih_reason_coaching_opportunity,
    t.ih_reason_enablement_opportunity,
    t.incorrect_level_raise_reason,
    t.tagged_pod,
    t.is_handoff_breached,
    t.is_internally_breached,
    t.is_externally_breached,
    t.is_extendedly_breached,
    t.is_l2_handoff_confirmed,
    t.was_first_assigned_to_platform_and_internally_escalated,
    t.was_manager_involved,
    t.is_the_employee_client_flagging_a_delay_or_error_on_a_payslip_or_payment,
    t.can_be_handled_by_the_support_team,
    t.is_long_process_workbench_link_valid,
    iff(t.deel_advance_decision ilike '%approved%', true, false) as is_deel_advance_approved,
    iff(t.poa_decision ilike '%approved%', true, false) as is_poa_approved,
    iff(t.eor_quote_decision ilike '%approved%', true, false) as is_eor_quote_approved,
    iff(t.tags_deescalate_to_support = true or jira.was_incorrectly_escalated = 'true', true, false) as was_incorrectly_escalated,
    ab.enduser_abandoned_after_5m_frt,
    case
        when t.handoff_destination is not null and t.last_handoff_at < (current_timestamp() - interval '27 hours') and tsd.hold_status_duration_hours > 24 then true   --27hs cause of GMT time
    end as is_delayed_handoff,
    case
        when
            t.form_name = 'Support Internal requests'
            and iff(original_ticket.tags_deescalate_to_support = true or jira.was_incorrectly_escalated = 'true', true, false)
            then true
    end as original_ticket_was_incorrectly_escalated,
    iff(metric.agent_work_time_sla_breaches > 0, true, false) as was_agent_work_time_sla_breached,
    iff(metric.requester_wait_time_sla_breaches > 0, true, false) as was_requester_wait_time_sla_breached,
    iff(metric.first_reply_time_sla_breaches > 0, true, false) as was_first_reply_time_sla_breached,
    iff(metric.next_reply_time_sla_breaches > 0, true, false) as was_next_reply_time_sla_breached,
    iff(metric.periodic_update_time_sla_breaches > 0, true, false) as was_periodic_update_time_sla_breached,
    iff(metric.resolution_time_sla_breaches > 0, true, false) as was_resolution_time_sla_breached,
    metric.is_agent_work_time_last_breach_still_unfulfilled,
    metric.is_requester_wait_time_last_breach_still_unfulfilled,
    metric.is_first_reply_time_last_breach_still_unfulfilled,
    metric.is_next_reply_time_last_breach_still_unfulfilled,
    metric.is_periodic_update_time_last_breach_still_unfulfilled,
    metric.is_resolution_time_last_breach_still_unfulfilled,
    t.has_autoclosed_tag,
    t.has_ai_sentiment_tag,
    t.has_negative_sentiment_tag,
    t.has_tag_l2_slack_consult,
    t.has_smb_pooled_scale_tag,
    t.has_pooled_scale_tx_to_support_tag,
    t.has_smb_tag,
    t.has_l1_voice_mail_tag,
    t.has_scheduled_call_tag,
    t.has_cx_transfer_to_another_pod_tag,
    t.is_tagged_proactive_call_incident as has_proactive_call_incident,
    t.tags_variance_used as is_variance_used,
    iff(t.tags_variance_used, coalesce(t.tags_variance_reason_unclear, false), null) as is_variance_reason_unclear,
    rpt.requester_previous_ticket_has_autoclosed_tag,
    iff(sc.ticket_id is not null, true, false) as is_call_successful,
    internal_help.was_internal_help_requested_on_this_ticket,
    internal_help.latest_support_internal_help_request_type as type_of_internal_help_requested_on_this_ticket,
    iff(t.form_name = 'Support Internal requests', true, false) as is_internal_help_ticket,
    t.is_spam_root_cause,
    t.was_closed_in_under_1_sec,
    t.exclude_from_analytics,

    -- Dates
    submitter.agent_cohort as internal_help_requester_cohort,
    submitter.agent_cohort_starting_flag as internal_help_requester_cohort_starting_flag,
    iff(t.created_at > submitter.agent_cohort_starting_flag, true, false) as internal_help_requester_cohort_flag,
    first_assignee.first_assignee_cohort,
    first_assignee.first_assignee_cohort_starting_flag,
    escalator.agent_cohort as escalator_cohort,
    escalator.agent_cohort_starting_flag as escalator_cohort_starting_flag,

    -- Timestamps
    t.created_at,
    t.due_at,
    t.updated_at,
    t.max_escalated_at, --This has all Escalations Stamps
    t.claimed_at,
    t.slack_consult_escalated_at,
    t.tag_l1_escalated_to_l2_support_at,
    t.first_assigned_at,
    t.last_handoff_at,   --- For SOP L2 only
    t.escalated_to_fintech_at,
    t.tag_handoff_breach_at,
    t.tag_internal_breach_at,
    t.tag_external_breach_at,
    t.tag_extended_breach_at,
    t.tag_platform_project_at,
    t.tag_dsat_no_involvement_at,
    t.tag_dsat_remediation_at,
    t.tag_l1_incorrect_level_raise_at,
    t.tag_escalated_to_phone_support_at,
    t.tag_l1_incident_at,
    t.tag_l1_incident_reviewed_at,
    t.tag_proactive_call_incident_at as proactive_call_incident_at,
    rpt.requester_previous_ticket_created_at,
    movements_from_orig.first_escalated_at,
    comments.first_public_comment_created_at,
    comments.last_public_comment_created_at,
    comments.first_agent_public_comment_created_at,
    comments.last_agent_public_comment_created_at,
    comments.first_requester_public_comment_created_at,
    comments.last_requester_public_comment_created_at,
    comments.last_cx_public_comment_created_at,
    comments.last_hrx_public_comment_created_at,
    comments.last_payroll_public_comment_created_at,
    comments.first_comment_created_at,
    comments.last_comment_created_at,
    comments.first_agent_comment_created_at,
    comments.last_agent_comment_created_at,
    comments.first_requester_comment_created_at,
    comments.last_requester_comment_created_at,
    rci.last_root_cause_date,
    escalated_from.created_at as ticket_escalated_from_created_at,
    metric.agent_work_time_breached_at,
    metric.requester_wait_time_breached_at,
    metric.first_reply_time_breached_at,
    metric.next_reply_time_breached_at,
    metric.periodic_update_time_breached_at,
    metric.resolution_time_breached_at,
    calcom.first_booking_started_at as first_calcom_booking_started_at,
    calcom.last_booking_started_at as last_calcom_booking_started_at,

    -- Semi-structured data
    comments.agent_comments_list,
    comments.requester_comments_list,
    comments.all_comments_list



from
    zd_tickets as t
    -- ticket table joins
    left join zd_tickets as original_ticket
        on t.internal_request_original_ticket_id = original_ticket.ticket_id
    left join zd_tickets as escalated_ticket
        on t.escalated_side_ticket_id = escalated_ticket.ticket_id
    left join zd_tickets as escalated_from
        on t.escalated_from_ticket_id = escalated_from.ticket_id
    left join internal_help_tickets as internal_help
        on t.ticket_id = internal_help.internal_request_original_ticket_id
    -- user table joins
    left join zd_users as escalated_assignee
        on escalated_ticket.assignee_id = escalated_assignee.user_id
    left join zd_users as escalator
        on t.escalator_user_id = escalator.user_id
    left join zd_users as submitter
        on t.submitter_id = submitter.user_id
    left join zd_users as req
        on t.requester_id = req.user_id
    left join zd_users as feedback_agent
        on t.feedback_agent_id = feedback_agent.user_id
    left join zd_users as incident_agent
        on t.agent_assigned_atm_incident_raised_user_id = incident_agent.user_id
    -- other joins
    left join first_ever_assignee as first_assignee
        on t.ticket_id = first_assignee.ticket_id
    left join comments_aggregated as comments
        on t.ticket_id = comments.ticket_id
    left join {{ ref('int_zendesk_support_deel__tickets_abandoned_chats') }} as ab
        on t.ticket_id = ab.ticket_id
    left join {{ ref('int_zendesk_support_deel__tickets_status_duration') }} as tsd
        on t.ticket_id = tsd.ticket_id
    left join {{ ref('int_zendesk_support_deel__root_cause_mapping') }} as rci
        on t.ticket_id = rci.ticket_id
    left join ticket_metrics as metric
        on t.ticket_id = metric.ticket_id
    left join zd_jira_datapoints as jira
        on coalesce(original_ticket.ticket_id, t.ticket_id) = jira.ticket_id
    left join count_reopens as reopens
        on t.ticket_id = reopens.ticket_id
    left join ticket_assignments as assignments
        on t.ticket_id = assignments.ticket_id
    left join requester_previous_ticket as rpt
        on t.ticket_id = rpt.ticket_id
    left join successful_calls as sc
        on t.ticket_id = sc.ticket_id
    left join calcom_bookings as calcom
        on t.ticket_id = calcom.zendesk_ticket_id
    left join movements_from_original as movements_from_orig
        on t.ticket_id::string = movements_from_orig.original_ticket_id::string
    left join movements_to_linked
        on t.ticket_id::string = movements_to_linked.linked_ticket_id::string
