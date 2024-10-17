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

base_conversation as (
    select *
    from {{ ref('int_zendesk_support_deel__tickets_base_conversation') }}
),

zd_slas as (
    select *
    from {{ ref('int_zendesk_support_deel__slas') }}
    where has_sla_target = true
),

eor_onboarding_dimensions as (
    select
        fl.invited_employee_email,
        fl.created_at,
        fl.deel_countersigned_ea_timestamp,
        fl.updated_at
    from {{ ref('base_eor_employee_onboarding_flows') }} as fl
    qualify
        row_number() over (partition by fl.invited_employee_email order by fl.created_at desc) = 1
),

events_history as (
    select *
    from {{ ref('int_zendesk_support_deel__events_history') }}
    where event_category in ('status', 'assign')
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

comments_aggregated as (
    select
        -- consider "public" comments
        ticket_id,
        min(case when is_public = true then created end) as first_public_comment_created_at,
        min(case when role = 'agent' and is_public = true then created end) as first_agent_public_comment_created_at,
        min(case when role = 'end-user' and is_public = true then created end) as first_requester_public_comment_created_at,
        max(case when is_public = true then created end) as last_public_comment_created_at,
        max(case when role = 'agent' and is_public = true then created end) as last_agent_public_comment_created_at,
        max(case when role = 'end-user' and is_public = true then created end) as last_requester_public_comment_created_at,
        max(case when is_customer_support = true and is_public = true then created end) as last_cx_public_comment_created_at,
        max(case when is_employee_experience = true and is_public = true then created end) as last_hrx_public_comment_created_at,
        max(case when is_payroll = true and is_public = true then created end) as last_payroll_public_comment_created_at,
        count(case when is_public = true then created end) as number_of_public_comments,
        count(case when is_public = true and role = 'agent' then ticket_id end) as number_of_agent_public_comments,
        count(case when is_public = true and role = 'end-user' then ticket_id end) as number_of_requester_public_comments,
        count(case when body ilike any ('%employee%', '%experience%') and is_public = true then 1 end) as number_of_hrx_public_comments,
        -- consider all comments types
        min(created) as first_comment_created_at,
        min(case when role = 'agent' then created end) as first_agent_comment_created_at,
        min(case when role = 'end-user' then created end) as first_requester_comment_created_at,
        max(created) as last_comment_created_at,
        max(case when role = 'agent' then created end) as last_agent_comment_created_at,
        max(case when role = 'end-user' then created end) as last_requester_comment_created_at,
        listagg(iff(role = 'agent', body, null), ' | ') within group (order by created) as agent_comments_list,
        listagg(iff(role = 'end-user', body, null), ' | ') within group (order by created) as requester_comments_list
    from base_conversation
    group by 1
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

zd_all_metrics_events as (
    select
        ticket_id,
        count(case when metric = 'agent_work_time' then ticket_id end) as count_agent_work_time,
        count(case when metric = 'requester_wait_time' then ticket_id end) as count_requester_wait_time,
        count(case when metric = 'first_reply_time' then ticket_id end) as count_first_reply_time,
        count(case when metric = 'next_reply_time' then ticket_id end) as count_next_reply_time,
        count(case when metric = 'periodic_update_time' then ticket_id end) as count_periodic_update_time,
        count(case when metric = 'agent_work_time' and is_sla_breached then ticket_id end) as count_agent_work_time_breach,
        count(case when metric = 'requester_wait_time' and is_sla_breached then ticket_id end) as count_requester_wait_time_breach,
        count(case when metric = 'first_reply_time' and is_sla_breached then ticket_id end)
            as count_first_reply_time_breach,
        count(case when metric = 'next_reply_time' and is_sla_breached then ticket_id end)
            as count_next_reply_time_breach,
        count(case when metric = 'periodic_update_time' and is_sla_breached then ticket_id end) as count_periodic_update_time_breach,
        max(case when metric = 'agent_work_time' and is_sla_breached then sla_breached_at end) as agent_work_time_breached_at,
        max(case when metric = 'requester_wait_time' and is_sla_breached then sla_breached_at end) as requester_wait_time_breached_at,
        max(case when metric = 'first_reply_time' and is_sla_breached then sla_breached_at end)
            as first_reply_time_breached_at,
        max(case when metric = 'next_reply_time' and is_sla_breached then sla_breached_at end)
            as next_reply_time_breached_at,
        max(case when metric = 'periodic_update_time' and is_sla_breached then sla_breached_at end) as periodic_update_time_breached_at,
        max(coalesce(metric = 'agent_work_time' and is_sla_breached and is_metric_fulfilled = false, false))
            as is_agent_work_time_last_breach_still_unfulfilled,
        max(coalesce(metric = 'requester_wait_time' and is_sla_breached and not is_metric_fulfilled = false, false))
            as is_requester_wait_time_last_breach_still_unfulfilled,
        max(coalesce(metric = 'first_reply_time' and is_sla_breached and not is_metric_fulfilled = false, false))
            as is_first_reply_time_last_breach_still_unfulfilled,
        max(coalesce(metric = 'next_reply_time' and is_sla_breached and not is_metric_fulfilled = false, false))
            as is_next_reply_time_last_breach_still_unfulfilled,
        max(coalesce(metric = 'periodic_update_time' and is_sla_breached and not is_metric_fulfilled = false, false))
            as is_periodic_update_time_last_breach_still_unfulfilled,
        max(case when metric = 'agent_work_time' then sla_name end) as agent_work_time_sla_name,
        max(case when metric = 'requester_wait_time' then sla_name end) as requester_wait_time_sla_name,
        max(case when metric = 'first_reply_time' then sla_name end) as first_reply_time_sla_name,
        max(case when metric = 'next_reply_time' then sla_name end) as next_reply_time_sla_name,
        max(case when metric = 'periodic_update_time' then sla_name end) as periodic_update_time_sla_name,
        max(case when metric = 'agent_work_time' and instance_id = 1 then business_minutes_used_to_fulfill_sla end) as total_minutes_agent_work_time,
        max(case when metric = 'requester_wait_time' and instance_id = 1 then business_minutes_used_to_fulfill_sla end)
            as total_minutes_requester_wait_time,
        max(case when metric = 'periodic_update_time' then business_minutes_used_to_fulfill_sla end)
            as total_minutes_periodic_update_time,
        avg(case when metric = 'first_reply_time' then business_minutes_used_to_fulfill_sla end) as avg_min_first_reply_time,
        avg(case when metric = 'next_reply_time' then business_minutes_used_to_fulfill_sla end) as avg_min_next_reply_time
    from zd_slas
    group by 1
),

first_status_update__and_comment_after_breach as (
    select
        b.ticket_id,
        min(eh.event_started_at) as first_status_update_after_breach_at,
        min(com.created) as first_comment_after_breach_at
    from
        zd_all_metrics_events as b
        left join events_history as eh
            on
                b.ticket_id = eh.ticket_id
                and eh.event_category = 'status'
                and b.requester_wait_time_breached_at <= eh.event_started_at
        left join base_conversation as com
            on
                b.ticket_id = com.ticket_id
                and b.requester_wait_time_breached_at <= com.created
                and com.is_public = true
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

fintech_first_reply as (
    select
        bc.ticket_id,
        bc.user_id as fintech_frt_user_id,
        bc.created as fintech_frt_at
    from
        zd_tickets as t
        left join base_conversation as bc
            on
                t.ticket_id = bc.ticket_id
                and t.escalated_to_fintech_at <= bc.created
                and bc.is_public = true
        left join zd_users as users
            on bc.user_id = users.user_id
    where contains(users.group_ids, '9073098537745') --- need ot check that the person who answered belongs to group FinTech Support
    qualify row_number() over (partition by bc.ticket_id order by bc.created asc) = 1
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
    t.ex_escalated_ticket_id,
    t.escalated_from_ticket_id,
    t.fin_crime_escalated_ticket_id,
    t.payroll_escalated_ticket_id,
    t.legal_escalated_ticket_id,
    t.mobility_escalated_ticket_id,
    t.global_payroll_escalated_ticket_id,
    t.escalated_side_ticket_id,
    t.escalator_user_id,
    t.side_ticket_id,
    t.deel_ai_conversation_id,
    t.zowie_conversation_id,
    t.quote_contract_id,
    t.internal_request_original_ticket_id,
    t.csat_owner_agent_id,
    t.first_escalation_assignee_id,
    t.first_proactive_call_assignee_id,
    ffr.fintech_frt_user_id,
    rpt.requester_previous_ticket_id,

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
    t.platform_internally_escalated_to,
    t.first_group_ever,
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

    t.first_proactive_call_assignee_name,
    feedback_agent.name as agent_filling_ticket_name,
    feedback_agent.support_team_lead as agent_filling_ticket_team,
    feedback_agent.pod_affiliation as agent_filling_ticket_pod,
    incident_agent.name as agent_assigned_atm_incident_raised,
    incident_agent.support_team_lead as team_assigned_atm_incident_raised,
    incident_agent.pod_affiliation as pod_agent_assigned_atm_incident_raised,
    fintech_first_reply_agent.name as fintech_frt_user_name,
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

    t.hrx_form_sla_breached_explain_what_happened,
    t.hrx_form_why_was_sla_breached,
    t.deel_advance_decision,
    t.poa_decision,
    t.eor_quote_decision,
    t.product_area,
    t.request_type,
    rci.last_chat_load_root_cause,
    rci.root_cause_team,
    iff(rci.root_cause_domain_mapping = 'Payroll Calulations', 'Payroll Calculations', rci.root_cause_domain_mapping) as custom_domain,
    rci.domain_product_team_mapping,
    rci.program_mapping,
    jira.team_owning_the_request as jira_escalated_team_owner,
    iff(jira.has_jira_l4_escalation >= 1 and t.jira_escalated_at is not null, true, false) as is_escalated_to_jira_eng_l3,
    coalesce(t.custom_root_cause_support, original_ticket.custom_root_cause_support) as custom_root_cause_support,
    escalated_ticket.status as escalated_side_ticket_status,
    escalated_ticket.priority as escalated_side_ticket_priority,
    escalated_ticket_assignee.name as escalated_ticket_assignee,
    ame.agent_work_time_sla_name,
    ame.requester_wait_time_sla_name,
    ame.first_reply_time_sla_name,
    ame.next_reply_time_sla_name,
    ame.periodic_update_time_sla_name,
    ame.total_minutes_agent_work_time,
    ame.total_minutes_requester_wait_time,
    ame.total_minutes_periodic_update_time,
    ame.avg_min_first_reply_time,
    ame.avg_min_next_reply_time,
    escalated_from_ticket.handoff_destination as escalated_ticket_handoffed_to,
    escalated_from_ticket.priority as ticket_escalated_from_priority,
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

    -- Numerics
    t.advance_amount,
    escalator.user_age as escalator_age,
    first_assignee.first_assignee_age,
    t.time_from_created_to_now_business_hours,
    t.time_from_created_to_now_hours,
    t.ai_sentiment_comment_count,
    tsd.hold_status_duration_hours,
    reopens.times_reopened,
    comments_aggregated.number_of_public_comments,
    comments_aggregated.number_of_agent_public_comments,
    comments_aggregated.number_of_requester_public_comments,
    comments_aggregated.number_of_hrx_public_comments,
    t.times_l2_escalated,
    ame.count_agent_work_time,
    ame.count_requester_wait_time,
    ame.count_first_reply_time,
    ame.count_next_reply_time,
    ame.count_periodic_update_time,
    ame.count_agent_work_time_breach,
    ame.count_requester_wait_time_breach,
    ame.count_first_reply_time_breach,
    ame.count_next_reply_time_breach,
    ame.count_periodic_update_time_breach,
    t.num_days_flagged_by_falcon,
    coalesce(internal_help.internal_help_assistance_requests, 0) as internal_help_assistance_requests_on_this_ticket,
    coalesce(internal_help.internal_help_transfer_approvals, 0) as internal_help_transfer_approvals_on_this_ticket,
    coalesce(internal_help.internal_help_escalations, 0) as internal_help_escalations_on_this_ticket,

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
    iff(t.status = 'hold' and jira.zd_has_active_jira_issues = 0, true, false) as zd_on_hold_with_jira_escalated_already_closed,
    iff(t.created_at between eodi.created_at and coalesce(eodi.deel_countersigned_ea_timestamp, eodi.updated_at), true, false)
        as is_submitted_during_employee_onboarding,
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
    iff(ame.count_agent_work_time_breach > 0, true, false) as was_resolution_sla_breached,
    iff(ame.count_requester_wait_time_breach > 0, true, false) as was_requester_wait_time_sla_breached,
    iff(ame.count_first_reply_time_breach > 0, true, false) as was_first_reply_sla_breached,
    iff(ame.count_next_reply_time_breach > 0, true, false) as was_next_reply_sla_breached,
    iff(ame.count_periodic_update_time_breach > 0, true, false) as was_periodic_update_time_sla_breached,
    ame.is_agent_work_time_last_breach_still_unfulfilled as is_resolution_last_breach_still_unfulfilled,
    ame.is_requester_wait_time_last_breach_still_unfulfilled,
    ame.is_first_reply_time_last_breach_still_unfulfilled,
    ame.is_next_reply_time_last_breach_still_unfulfilled,
    ame.is_periodic_update_time_last_breach_still_unfulfilled,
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
    t.jira_escalated_at,
    t.slack_consult_escalated_at,
    t.tag_l1_escalated_to_l2_support_at,
    t.first_solved_after_escalated_to_l2_support_at,
    t.last_handoff_at,   --- For SOP L2 only
    t.escalated_to_fintech_at,
    ffr.fintech_frt_at,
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
    t.first_escalated_at,
    comments_aggregated.first_public_comment_created_at,
    comments_aggregated.last_public_comment_created_at,
    comments_aggregated.first_agent_public_comment_created_at,
    comments_aggregated.last_agent_public_comment_created_at,
    comments_aggregated.first_requester_public_comment_created_at,
    comments_aggregated.last_requester_public_comment_created_at,
    comments_aggregated.last_cx_public_comment_created_at,
    comments_aggregated.last_hrx_public_comment_created_at,
    comments_aggregated.last_payroll_public_comment_created_at,
    comments_aggregated.first_comment_created_at,
    comments_aggregated.last_comment_created_at,
    comments_aggregated.first_agent_comment_created_at,
    comments_aggregated.last_agent_comment_created_at,
    comments_aggregated.first_requester_comment_created_at,
    comments_aggregated.last_requester_comment_created_at,
    rci.last_root_cause_date,
    escalated_from_ticket.created_at as ticket_escalated_from_created_at,
    ame.agent_work_time_breached_at,
    ame.requester_wait_time_breached_at,
    ame.first_reply_time_breached_at,
    ame.next_reply_time_breached_at,
    ame.periodic_update_time_breached_at,
    after_breach.first_status_update_after_breach_at,
    after_breach.first_comment_after_breach_at,
    calcom.first_booking_started_at as first_calcom_booking_started_at,
    calcom.last_booking_started_at as last_calcom_booking_started_at,

    -- Semi-structured data
    comments_aggregated.agent_comments_list,
    comments_aggregated.requester_comments_list



from
    zd_tickets as t
    -- ticket table joins
    left join zd_tickets as original_ticket
        on t.internal_request_original_ticket_id = original_ticket.ticket_id
    left join zd_tickets as escalated_ticket
        on t.escalated_side_ticket_id = escalated_ticket.ticket_id
    left join zd_tickets as escalated_from_ticket
        on t.escalated_from_ticket_id = escalated_from_ticket.ticket_id
    left join internal_help_tickets as internal_help
        on t.ticket_id = internal_help.internal_request_original_ticket_id
    left join fintech_first_reply as ffr
        on t.ticket_id = ffr.ticket_id
    -- user table joins
    left join zd_users as escalated_ticket_assignee
        on escalated_ticket.assignee_id = escalated_ticket_assignee.user_id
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
    left join zd_users as fintech_first_reply_agent
        on ffr.fintech_frt_user_id = fintech_first_reply_agent.user_id
    -- other joins
    left join first_ever_assignee as first_assignee
        on t.ticket_id = first_assignee.ticket_id
    left join comments_aggregated
        on t.ticket_id = comments_aggregated.ticket_id
    left join {{ ref('int_zendesk_support_deel__tickets_abandoned_chats') }} as ab
        on t.ticket_id = ab.ticket_id
    left join {{ ref('int_zendesk_support_deel__tickets_status_duration') }} as tsd
        on t.ticket_id = tsd.ticket_id
    left join {{ ref('int_zendesk_support_deel__root_cause_mapping') }} as rci
        on t.ticket_id = rci.ticket_id
    left join zd_all_metrics_events as ame
        on t.ticket_id = ame.ticket_id
    left join zd_jira_datapoints as jira
        on coalesce(original_ticket.ticket_id, t.ticket_id) = jira.ticket_id
    left join count_reopens as reopens
        on t.ticket_id = reopens.ticket_id
    left join requester_previous_ticket as rpt
        on t.ticket_id = rpt.ticket_id
    left join first_status_update__and_comment_after_breach as after_breach
        on t.ticket_id = after_breach.ticket_id
    left join successful_calls as sc
        on t.ticket_id = sc.ticket_id
    left join eor_onboarding_dimensions as eodi --Join for employee onboarding dashboard - inbound email
        on submitter.email = eodi.invited_employee_email and inbound_or_outbound = 'inbound'
    left join calcom_bookings as calcom
        on t.ticket_id = calcom.zendesk_ticket_id
