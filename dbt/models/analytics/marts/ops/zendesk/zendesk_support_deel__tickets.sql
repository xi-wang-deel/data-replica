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

ticket_metrics as (
    select *
    from {{ ref('int_zendesk_support_deel__ticket_metrics') }}
),

events_history as (
    select *
    from {{ ref('int_zendesk_support_deel__events_history') }}
),

groups as (
    select
        group_id,
        group_subcategory_lower,
        group_category_lower
    from {{ ref('stg_zendesk_support_deel__groups') }}
),

intryc_evaluations as (--CTE to get latest intryc evaluations score per ZD_ticket
    select
        ie.intryc_ticket_id,
        ie.zendesk_ticket_id,
        ie.reviewee_name as intryc_reviewee_name,
        ie.score as intryc_evaluation_score
    from {{ ref('int_intryc_evaluations') }} as ie
    where ie.evaluation_status = 'COMPLETED'
    qualify row_number() over (partition by ie.zendesk_ticket_id order by ie.completed_at desc) = 1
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
        event_assigned_group as moved_from,
        event_assigned_agent_name as moved_by,
        movement_event_moved_to_tool as moved_to_tool,
        movement_event_moved_from_tool as moved_from_tool
    from
        events_history
    where
        event_category in ('escalation', 'deescalation')
),

root_ticket as (
    select *
    from {{ ref('int_zendesk_support_deel__root_ticket_mapping') }}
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
        min_by(moved_from, case when movement_type = 'escalation' then moved_at end) as escalated_from_group_name,
        min_by(moved_by, case when movement_type = 'escalation' then moved_at end) as escalated_by_agent,
        boolor_agg(movement_type = 'escalation') as is_this_an_escalated_ticket,
        count_if(movement_type = 'deescalation') as incorrect_escalations_from_this_ticket,
        count_if(movement_type = 'deescalation' and moved_from_tool = 'zendesk') as incorrect_zd_escalations_from_this_ticket,
        count_if(movement_type = 'deescalation' and moved_from_tool = 'jira') as incorrect_jira_escalations_from_this_ticket
    from ticket_movements
    where
        moved_to_tool = 'zendesk' --filter out jira tickets as these cannot be joined
    group by 1, 2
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
    t.escalated_from_ticket_id,
    t.transferred_from_ticket_id,
    t.follow_up_from_ticket_id,
    t.escalated_side_ticket_id,
    t.escalator_user_id,
    t.side_ticket_id,
    t.deel_ai_conversation_id,
    t.zowie_conversation_id,
    t.internal_request_original_ticket_id,
    t.csat_owner_agent_id,
    t.legal_entity_id,
    ine.intryc_ticket_id,
    rpt.requester_previous_ticket_id,
    coalesce(root.root_ticket_id, t.ticket_id) as root_ticket_id,
    coalesce(req.profile_organization_id, t.ticket_linked_organization_id) as deel_organization_id,

    -- Strings
    t.created_date_category,
    t.created_half_interval,
    t.description,
    t.priority,
    t.recipient_email,
    t.type,
    t.via_channel,
    t.via_channel_category,
    t.relationship_to_source,
    t.status,
    t.subject,
    t.form_name,
    t.first_ever_form_name,
    t.user_role_in_admin,
    t.via_source_from_title,
    t.issue_type,
    t.entry_point,
    t.requester_country,
    rpt.requester_previous_ticket_recipient_email,
    t.employee_country,
    t.support_internal_help_request_type,
    t.opening_team_identity,
    t.what_is_your_request_or_inquiry_related_to,
    t.what_is_the_target_pod,
    t.why_did_the_user_reach_out,
    t.internal_help_reason,
    t.all_tags_aggregated,
    t.first_group_ever,
    t.first_group_category_ever,
    t.second_group_ever,
    t.last_group_ever,
    t.last_group_category_ever,
    t.first_group_subcategory_ever,
    t.escalated_ticket_last_group_ever,
    t.last_group_ever_incl_escalated_ticket,
    t.zd_profile_type,
    t.all_admin_tags_aggregated,
    t.sf_tier,
    t.sf_team_size,
    t.first_solver_name,
    t.agent_feedback,
    t.what_is_the_issue_about_techops,
    t.explain_the_core_issue_reported_techops,
    t.od_article_efficiency,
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
    t.reason_for_fast_lane,
    t.manual_long_process_category,
    t.credit_control_reason,
    t.long_process_tracker_status,
    t.long_process_workbench_tracker_value,
    t.long_process_sla_business_days,
    t.hofy_product_area,
    t.g2n_was_the_variance_report_used,
    t.g2n_why_do_we_still_need_to_escalate,
    t.g2n_what_was_the_reason_provided,
    t.g2n_have_you_been_overpaid_or_underpaid,
    t.escalation_decline_reason,
    t.custom_fincrime_ops_case_category,
    t.escalation_macro_type,
    t.fintech_escalation_type,
    t.success_scale_pooled_request_type,
    t.first_comment_public_or_internal,
    t.last_comment_from_agent_or_requester,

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

    submitter.name as submitter_name,
    submitter.email as submitter_email,
    submitter.role as submitter_role,
    submitter.pod_affiliation as submitter_pod,
    submitter.support_team_lead as submitter_team_lead,
    iff(submitter.role = 'agent', true, false) as is_submitter_agent,
    iff(submitter.role = 'admin', true, false) as is_submitter_admin,
    iff(submitter.role in ('agent', 'admin'), true, false) as is_submitter_deel,
    iff(submitter.email like '%@deel.com%', 'internal', 'customer') as submitter_category,



    t.deel_advance_decision,
    t.poa_decision,
    t.eor_quote_decision,
    t.product_area,
    t.request_type,

    -- Root Cause details
    -- Zendesk RC - Original field
    coalesce(t.zd_rc_0, original_ticket.zd_rc_0) as zd_rc_0,
    t.zd_rc_0_domain,
    t.zd_rc_0_product_team,
    t.zd_rc_0_business_unit,
    t.zd_rc_0_primary_product_code,
    t.zd_rc_0_product_vertical,
    -- Zendesk RC - New App Selector
    t.zd_rc_from_new_app_0,
    t.zd_rc_from_new_app_0_domain,
    t.zd_rc_from_new_app_0_product_team,
    t.zd_rc_from_new_app_0_product_vertical,
    -- Zendesk RC - DS Assigned RC (3)
    t.ds_zd_rc_3,
    t.ds_zd_rc_3_domain,
    t.ds_zd_rc_3_product_team,
    t.ds_zd_rc_3_product_vertical,
    -- Zendesk RC - DS Summary (1)
    t.ds_zd_rc_summary_1,
    t.ds_zd_rc_itemised_1,
    -- Zendesk RC - DS Contextual (2)
    t.ds_zd_rc_contextual_category_2,
    t.ds_zd_rc_contextual_subcategory_2,
    t.ds_zd_rc_contextual_summary_2,
    t.ds_zd_rc_contextual_top_issues_2,
    -- Zendesk App -Embedded AI in ZD UI
    t.zd_app_ai_sentiment,
    t.zd_app_ai_sentiment_reasoning,
    t.zd_app_ai_summary,
    t.zd_app_ai_urgency_check,
    t.zd_app_ai_urgency_comment_posted,
    t.zd_app_ai_urgency_detector_flow,
    --t.ai_ticket_issue_summary,
    --t.ai_ticket_issue_itemised,
    -------------------------------

    -- SLA
    metric.agent_work_time_sla_name,
    metric.requester_wait_time_sla_name,
    metric.first_reply_time_sla_name,
    metric.next_reply_time_sla_name,
    metric.periodic_update_time_sla_name,
    metric.resolution_time_sla_name,

    -- Escalated
    escalated_from.priority as ticket_escalated_from_priority,
    escalated_ticket.status as escalated_side_ticket_status,
    escalated_ticket.priority as escalated_side_ticket_priority,
    escalated_assignee.name as escalated_ticket_assignee,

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
    movements_to_linked.escalated_from_group_name,
    movements_to_linked.escalated_by_agent,
    movements_to_linked.escalated_from_level,
    coalesce(movements_to_linked.incorrect_escalations_from_this_ticket, 0) as incorrect_escalations_from_this_ticket,
    coalesce(movements_to_linked.incorrect_zd_escalations_from_this_ticket, 0) as incorrect_zd_escalations_from_this_ticket,
    coalesce(movements_to_linked.incorrect_jira_escalations_from_this_ticket, 0) as incorrect_jira_escalations_from_this_ticket,


    -- Other Strings
    case
        when t.form_name = 'Support Internal requests' and submitter.role = 'agent'
            then submitter.support_team_lead
    end as internal_help_requester_team_lead,
    case
        when t.form_name = 'Support Internal requests' and submitter.role = 'agent'
            then submitter.pod_affiliation
    end as internal_help_requester_pod,
    case
        when t.outbound_inbound = 'outbound_ticket' then 'outbound'
        when t.outbound_inbound = 'inbound_ticket' then 'inbound'
        else t.outbound_inbound -- leaving it for possible nulls or errors
    end as outbound_inbound,
    iff( -- TODO: deprecate this field and rely instead on new outbound_inbound field
        (is_submitter_agent = true or is_submitter_admin) --submitter is a DEEL Member
        and t.recipient_email is not null -- Recipient must be a user to classify API-created tickets
        and coalesce(t.tags_escalated_from_support, false) = false, -- for L2 API created tickets No escalation tag  are outbound, otherwise inbound escalated tickets
        'outbound', 'inbound'
    ) as inbound_or_outbound,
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
            then coalesce(g.group_subcategory_lower, g.group_category_lower)
        when is_l1_customer_support_ticket = true
            then movements_from_orig.last_escalated_to_group
    end as absorbed_by_group,
    coalesce(req.worker_type, 'Unknown') as worker_type,
    ine.intryc_reviewee_name,
    t.mobility_case_link,
    t.link_to_slack_message,

    -- Numerics
    escalator.user_age as escalator_age,
    first_assignee.first_assignee_age,
    t.time_from_created_to_now_business_hours,
    t.time_from_created_to_now_hours,
    t.zd_app_ai_sentiment_comment_count,
    tsd.hold_status_duration_hours,
    reopens.times_reopened,
    t.number_of_public_comments,
    t.number_of_agent_public_comments,
    t.number_of_requester_public_comments,
    t.number_of_internal_comments,
    t.number_of_agent_internal_comments,
    t.number_of_requester_internal_comments,
    t.number_of_hrx_public_comments,
    t.number_of_attachments,
    t.number_of_agent_attachments,
    t.number_of_requester_attachments,
    metric.agent_work_time_sla_instances,
    metric.requester_wait_time_sla_instances,
    metric.first_reply_time_sla_instances,
    metric.next_reply_time_sla_instances,
    metric.periodic_update_time_sla_instances,
    metric.reply_time_metric_instances,
    metric.next_reply_time_metric_instances,
    metric.periodic_update_time_metric_instances,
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
    metric.total_next_reply_time_business_seconds,
    metric.total_next_reply_time_calendar_seconds,
    metric.agent_work_time_business_seconds,
    metric.agent_work_time_calendar_seconds,
    metric.total_periodic_update_time_business_seconds,
    metric.total_periodic_update_time_calendar_seconds,
    metric.total_reply_time_business_seconds,
    metric.total_reply_time_calendar_seconds,
    metric.speed_of_answer_business_seconds,
    metric.speed_of_answer_calendar_seconds,
    metric.first_reply_time_sla_target_in_minutes,
    metric.resolution_time_sla_target_in_minutes,
    metric.requester_wait_time_sla_target_in_minutes,
    metric.next_reply_time_sla_target_in_minutes,
    metric.agent_work_time_sla_target_in_minutes,
    metric.periodic_update_time_sla_target_in_minutes,
    metric.current_first_reply_time_sla_breaches,
    metric.current_next_reply_time_sla_breaches,
    metric.current_resolution_time_sla_breaches,
    metric.current_requester_wait_time_sla_breaches,
    metric.current_agent_work_time_sla_breaches,
    metric.current_periodic_update_time_sla_breaches,
    metric.current_first_reply_time_sla_target_in_minutes,
    metric.current_next_reply_time_sla_target_in_minutes,
    metric.current_resolution_time_sla_target_in_minutes,
    metric.current_requester_wait_time_sla_target_in_minutes,
    metric.current_agent_work_time_sla_target_in_minutes,
    metric.current_periodic_update_time_sla_target_in_minutes,
    t.num_days_flagged_by_falcon,
    coalesce(internal_help.internal_help_assistance_requests, 0) as internal_help_assistance_requests_on_this_ticket,
    coalesce(internal_help.internal_help_transfer_approvals, 0) as internal_help_transfer_approvals_on_this_ticket,
    coalesce(internal_help.internal_help_escalations, 0) as internal_help_escalations_on_this_ticket,
    t.seconds_spent_on_last_ticket_update,
    t.total_seconds_spent_on_ticket,
    t.duration_ft_pending_fintech_support,
    t.duration_ft_pending_internal_escalations,
    t.duration_ft_pending_psp,
    coalesce(assignments.assignments, 0) as assignments,
    coalesce(assignments.distinct_assignees, 0) as distinct_assignees,
    coalesce(assignments.handlings, 0) as handlings,
    ine.intryc_evaluation_score,

    -- Booleans
    t.brand_is_active,
    t.brand_is_default,
    t.tags_escalated_from_support,
    t.tags_deescalate_to_support,
    t.is_tagged_support_ticket,
    t.tags_inhouse_support_chat,
    t.tags_is_tagged_copilot_loaded,
    t.tags_copilot_suggestion_inserted,
    t.has_incidents,
    t.is_public,
    t.is_jira_active,
    t.is_norah,
    t.is_cx_escalated,
    t.is_cx_escalated_to_ex,
    t.is_cx_escalated_to_external_teams,
    t.is_cx_escalated_to_techops,
    t.is_cx_escalated_to_jira,
    t.is_cx_escalated_to_mobility,
    t.is_isaac,
    t.is_layla,
    t.is_client_pod,
    t.is_core_pod,
    t.is_country_pod,
    t.is_reviews_pod,
    t.has_tag_client_churn_risk,
    t.has_tag_csm_to_call_client_or_request_to_call_client,
    t.has_tag_upset_client,
    t.is_fastlane_approved,
    t.is_fastlane_declined,
    t.tags_l2_confirmed,
    t.ticket_linked_organization_id,
    t.is_org_tagged_paygroup_in_admin,
    t.is_org_tagged_ab_test_control_group_in_admin,
    t.is_org_tagged_ab_test_experimental_group_in_admin,
    t.tags_escalated_to_phone_support,
    t.ih_reason_coaching_opportunity,
    t.ih_reason_enablement_opportunity,
    t.incorrect_level_raise_reason,
    t.tagged_pod,
    t.was_manager_involved,
    t.is_the_employee_client_flagging_a_delay_or_error_on_a_payslip_or_payment,
    t.can_be_handled_by_the_support_team,
    t.is_long_process_workbench_link_valid,
    t.is_ae_leading_the_convo,
    iff(t.deel_advance_decision ilike '%approved%', true, false) as is_deel_advance_approved,
    iff(t.poa_decision ilike '%approved%', true, false) as is_poa_approved,
    iff(t.eor_quote_decision ilike '%approved%', true, false) as is_eor_quote_approved,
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
    metric.is_current_first_reply_time_last_breach_still_unfulfilled,
    metric.is_current_next_reply_time_last_breach_still_unfulfilled,
    metric.is_current_resolution_time_last_breach_still_unfulfilled,
    metric.is_current_agent_work_time_last_breach_still_unfulfilled,
    metric.is_current_requester_wait_time_last_breach_still_unfulfilled,
    metric.is_current_periodic_update_time_last_breach_still_unfulfilled,
    t.has_autoclosed_tag,
    t.has_ai_sentiment_tag,
    t.has_negative_sentiment_tag,
    t.has_l1_voice_mail_tag,
    t.has_scheduled_call_tag,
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
    iff(t.created_at > escalator.agent_cohort_starting_flag, true, false) as escalator_cohort_flag,
    escalator.agent_cohort_starting_flag as escalator_cohort_starting_flag,

    -- Timestamps
    t.created_at,
    t.due_at,
    t.updated_at,
    t.max_escalated_at, --This has all Escalations Stamps
    t.first_assigned_at,
    t.last_handoff_at,   --- For SOP L2 only
    t.tag_l1_incident_at,
    t.tag_l1_incident_reviewed_at,
    rpt.requester_previous_ticket_created_at,
    movements_from_orig.first_escalated_at,
    t.first_public_comment_created_at,
    t.first_internal_comment_created_at,
    t.last_public_comment_created_at,
    t.first_agent_public_comment_created_at,
    t.last_agent_public_comment_created_at,
    t.first_requester_public_comment_created_at,
    t.last_requester_public_comment_created_at,
    t.last_cx_public_comment_created_at,
    t.last_hrx_public_comment_created_at,
    t.last_payroll_public_comment_created_at,
    t.first_comment_created_at,
    t.last_comment_created_at,
    t.first_agent_comment_created_at,
    t.last_agent_comment_created_at,
    t.first_requester_comment_created_at,
    t.last_requester_comment_created_at,
    t.org_tagged_ab_test_control_group_in_admin_at,
    t.org_tagged_ab_test_experimental_group_in_admin_at,
    escalated_from.created_at as ticket_escalated_from_created_at,
    metric.agent_work_time_breached_at,
    metric.requester_wait_time_breached_at,
    metric.first_reply_time_breached_at,
    metric.next_reply_time_breached_at,
    metric.periodic_update_time_breached_at,
    metric.resolution_time_breached_at,
    metric.current_agent_work_time_breached_at,
    metric.current_requester_wait_time_breached_at,
    metric.current_first_reply_time_breached_at,
    metric.current_next_reply_time_breached_at,
    metric.current_periodic_update_time_breached_at,
    metric.current_resolution_time_breached_at,
    calcom.first_booking_started_at as first_calcom_booking_started_at,
    calcom.last_booking_started_at as last_calcom_booking_started_at,
    t.solved_at,
    t.first_open_at,

    -- Semi-structured data
    t.agent_comments_list,
    t.agent_public_comments_list,
    t.agent_internal_comments_list,
    t.requester_comments_list,
    t.all_comments_list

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
    left join groups as g
        on t.group_id = g.group_id
    left join first_ever_assignee as first_assignee
        on t.ticket_id = first_assignee.ticket_id
    left join {{ ref('int_zendesk_support_deel__tickets_status_duration') }} as tsd
        on t.ticket_id = tsd.ticket_id
    left join ticket_metrics as metric
        on t.ticket_id = metric.ticket_id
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
    left join root_ticket as root
        on t.ticket_id::string = root.ticket_id::string
    left join intryc_evaluations as ine
        on t.ticket_id::string = ine.zendesk_ticket_id::string
