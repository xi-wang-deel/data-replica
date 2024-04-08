--zendesk_support_deel__tickets.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'zendesk_support',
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

zd_tickets_field_history as (
    select *
    from {{ ref('int_zendesk_support_deel__tickets_field_history') }}
),

zd_tickets_comments as (
    select *
    from {{ ref('int_zendesk_support_deel__tickets_comments') }}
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

group_members as (
    select *
    from {{ ref('stg_zendesk_support_deel__groups_members') }}
),

deel_decision_on_root_cause as (----esto deberia ser en mart
    select
        t.ticket_id,
        max(iff(t.field_name = '1900004961013', t.value, null)) as deel_advance_decision,
        max(iff(t.field_name = '1900004963053', t.value, null)) as poa_decision,
        max(iff(t.field_name = 'EOR Quotes - Root Cause', t.value, null)) as eor_quote_decision, -- is a custom_field, already joined in field_history
        max(iff(t.field_name = 'Product Area', t.value, null)) as product_area,
        max(iff(t.field_name = 'What is your request or inquiry related to?', t.value, null)) as request_type
    from
        zd_tickets_field_history as t
    where
        t.field_name in ('1900004961013', '1900004963053', 'EOR Quotes - Root Cause', 'Product Area', 'What is your request or inquiry related to?')
        and t.is_update_active = 'Yes'
    group by 1
),

agents_filling_in_ticket as (
    select
        t.ticket_id,
        max(iff(t.field_name = 'How easy/difficult was this to handle?', t.user_id, null)) as agent_filling_difficulty,
        max(iff(t.field_name = 'Agent Feedback', t.user_id, null)) as agent_filling_feedback,
        max(iff(
            t.field_name in (
                'Is there a relevant OpenDeel article?',
                'Is the relevant information available in Open Deel?',
                'Would you suggest adding it in Open Deel?'
            ),
            t.user_id, null
        )) as agent_filling_if_article,
        max(iff(t.field_name = 'Link to OpenDeel article used', t.user_id, null)) as agent_filling_article_link,
        max(iff(t.field_name = 'Was screen sharing used?', t.user_id, null)) as agent_filling_screemsharing,
        max(iff(t.field_name = 'Incident Type', t.agent_assigned_id, null)) as agent_assigned_atm_incident_raised

    from
        zd_tickets_field_history as t
    where
        t.field_name in (
            'How easy/difficult was this to handle?',
            'Agent Feedback',
            'Is there a relevant OpenDeel article?',
            'Link to OpenDeel article used',
            'Was screen sharing used?',
            'Incident Type'
        )
        and t.is_update_active = 'Yes'
    group by 1
),

last_comment as (
    select
        ticket_id,
        max(case when comment_author_role = 'Agent' and is_public = true then created end) as last_agent_comment_created_at,
        max(case when comment_author_role = 'Requester' and is_public = true then created end) as last_requestor_comment_created_at,
        max(case when is_employee_experience = true and is_public = true then created end) as last_employee_experience_comment_created_at,
        max(case when is_payroll = true and is_public = true then created end) as last_payroll_comment_created_at,
        max(case when is_customer_support = true and is_public = true then created end) as last_customer_support_comment_created_at
    from zd_tickets_comments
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
        count(case when metric = 'reply_time' and instance_id = 1 then ticket_id end) as count_first_reply_time,
        count(case when metric = 'reply_time' and instance_id != 1 then ticket_id end) as count_next_reply_time,
        count(case when metric = 'periodic_update_time' then ticket_id end) as count_periodic_update_time,
        count(case when metric = 'agent_work_time' and sla_breached_at is not null then ticket_id end) as count_agent_work_time_breach,
        count(case when metric = 'requester_wait_time' and sla_breached_at is not null then ticket_id end) as count_requester_wait_time_breach,
        count(case when metric = 'reply_time' and sla_breached_at is not null and instance_id = 1 then ticket_id end)
            as count_first_reply_time_breach,
        count(case when metric = 'reply_time' and sla_breached_at is not null and instance_id != 1 then ticket_id end)
            as count_next_reply_time_breach,
        count(case when metric = 'periodic_update_time' and sla_breached_at is not null then ticket_id end) as count_periodic_update_time_breach,
        max(case when metric = 'agent_work_time' and sla_breached_at is not null then sla_breached_at end) as agent_work_time_breached_at,
        max(case when metric = 'requester_wait_time' and sla_breached_at is not null then sla_breached_at end) as requester_wait_time_breached_at,
        max(case when metric = 'reply_time' and sla_breached_at is not null and instance_id = 1 then sla_breached_at end)
            as first_reply_time_breached_at,
        max(case when metric = 'reply_time' and sla_breached_at is not null and instance_id != 1 then sla_breached_at end)
            as next_reply_time_breached_at,
        max(case when metric = 'periodic_update_time' and sla_breached_at is not null then sla_breached_at end) as periodic_update_time_breached_at,
        max(case when metric = 'agent_work_time' then sla_name end) as agent_work_time_sla_name,
        max(case when metric = 'requester_wait_time' then sla_name end) as requester_wait_time_sla_name,
        max(case when metric = 'reply_time' and instance_id = 1 then sla_name end) as first_reply_time_sla_name,
        max(case when metric = 'reply_time' and instance_id != 1 then sla_name end) as next_reply_time_sla_name,
        max(case when metric = 'periodic_update_time' then sla_name end) as periodic_update_time_sla_name,
        max(case when metric = 'agent_work_time' and instance_id = 1 then business_minutes_used_to_fulfill_sla end) as total_minutes_agent_work_time,
        max(case when metric = 'requester_wait_time' and instance_id = 1 then business_minutes_used_to_fulfill_sla end)
            as total_minutes_requester_wait_time,
        max(case when metric = 'periodic_update_time' then business_minutes_used_to_fulfill_sla end)
            as total_minutes_periodic_update_time,
        avg(case when metric = 'reply_time' and instance_id = 1 then business_minutes_used_to_fulfill_sla end) as avg_min_first_reply_time,
        avg(case when metric = 'reply_time' and instance_id != 1 then business_minutes_used_to_fulfill_sla end) as avg_min_next_reply_time
    from {{ ref('int_zendesk_support_deel__slas') }}
    group by 1
),

first_status_update__and_comment_after_breach as (
    select
        b.ticket_id,
        min(tfh.updated) as first_status_update_after_breach_at,
        min(com.created) as first_comment_after_breach_at
    from
        zd_all_metrics_events as b
        left join zd_tickets_field_history as tfh
            on
                b.ticket_id = tfh.ticket_id
                and tfh.field_name = 'status'
                and b.requester_wait_time_breached_at <= tfh.updated
        left join zd_tickets_comments as com
            on
                b.ticket_id = com.ticket_id
                and com.is_public = true
                and b.requester_wait_time_breached_at <= com.created
    group by 1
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

count_reopens as (
    select
        ticket_id,
        count(*) as times_reopened
    from zd_tickets_field_history
    where was_reopened = true
    group by 1
    having times_reopened > 0
),

count_l2_escalated_tickets as (
    select
        ticket_id,
        count(*) as times_l2_escalated
    from zd_tickets_field_history
    where
        field_name in ('Payroll Escalated ticket', 'Ex escalated ticket')
        and value != ''
    group by 1
    having times_l2_escalated > 0
),

count_comments as (
    select
        ticket_id,
        count(created) as number_of_comments,
        count(case when is_public = true and body ilike any ('%employee%', '%experience%') then 1 end) as number_of_ex_comments
    from
        zd_tickets_comments
    group by 1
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
        left join group_members as gm
            on bc.user_id = gm.user_id
    where gm.group_id = 9073098537745 --- need ot check that the person who answered belongs to group FinTech Support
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
        lag(t.recipient) over (partition by t.requester_id order by t.created_at asc) as requester_previous_ticket_recipient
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
    t.ticket_form_id,
    t.via_source_from_id,
    t.custom_sunshine_user_id,
    t.custom_sunshine_conversation_id,
    t.custom_ex_escalated_ticket,
    t.custom_ticket_escalated_from,
    t.custom_fin_crime_escalated_ticket,
    t.custom_payroll_escalated_ticket,
    t.custom_legal_escalated_ticket,
    t.custom_mobility_escalated_ticket,
    t.custom_global_payroll_escalated_ticket,
    coalesce(
        t.custom_ex_escalated_ticket,
        t.custom_fin_crime_escalated_ticket,
        t.custom_payroll_escalated_ticket,
        t.custom_payroll_escalated_ticket,
        t.custom_legal_escalated_ticket,
        t.custom_mobility_escalated_ticket,
        t.custom_ticket_escalated_from
    ) as escalated_side_ticket,
    t.custom_escalator_id,
    t.custom_side_ticket_id,
    t.quote_contract_id,
    t.internal_request_original_ticket_id,
    t.custom_agent_owning_csat_id,
    ffr.fintech_frt_user_id,
    rpt.requester_previous_ticket_id,

    -- Strings
    t.created_date_category,
    t.created_half_interval,
    t.description,
    t.priority,
    t.recipient,
    t.type,
    t.url,
    t.via_channel,
    t.via_channel_category,
    t.via_source_rel,
    t.status,
    t.subject,
    t.form_name,
    t.first_ever_form_name,
    t.custom_root_cause_employee_experience_,
    t.custom_role,
    t.via_source_from_title,
    t.custom_issue_type,
    t.custom_manual_kyc_root_cause,
    t.custom_country,
    t.custom_new_kyc_request_root_cause,
    t.custom_employee_country,
    t.custom_support_internal_help_request_type,
    t.opening_team_identity,
    t.custom_what_is_your_request_or_inquiry_related_to_,
    t.what_is_the_target_pod,
    t.custom_why_did_the_user_reach_out,
    t.custom_internal_help_reason,
    t.core_ops_program,
    t.custom_timezone,
    t.submitter_name,
    t.submitter_role,
    t.submitter_email,
    t.submitter_category,
    t.escalator_name,
    t.escalator_team_lead,
    t.escalator_pod,
    t.internal_help_requester_team_lead,
    t.internal_help_requester_pod,
    t.submitter_team_lead,
    t.submitter_pod,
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
    t.first_assignee_name,
    t.first_assignee_support_team_lead,
    t.first_assignee_pod_affiliation,
    t.first_solver_name,
    t.custom_why_sla_missed,
    t.custom_how_easy_difficult_was_this_to_handle,
    t.custom_agent_feedback,
    t.custom_is_there_a_relevant_open_deel_article,
    t.custom_is_the_relevant_information_available_in_open_deel,
    t.custom_would_you_suggest_adding_it_in_open_deel,
    t.custom_link_to_open_deel_article_used,
    t.custom_was_screen_sharing_used,
    t.custom_destination_country,
    t.incident_type,
    t.has_manager_reviewed,
    t.is_this_a_long_process,
    t.reason_for_incident_and_action,
    t.incident_comment,
    t.what_action_is_required_from_payroll,
    t.choose_the_stakeholder,
    t.ai_sentiment,
    t.ai_sentiment_reasoning,
    t.manual_long_process_category,
    ur7.name as agent_filling_ticket_name,
    ur7.support_team_lead as agent_filling_ticket_team,
    ur7.pod_affiliation as agent_filling_ticket_pod,
    ur8.name as agent_assigned_atm_incident_raised,
    ur8.support_team_lead as team_assigned_atm_incident_raised,
    ur8.pod_affiliation as pod_agent_assigned_atm_incident_raised,
    ur9.name as fintech_frt_user_name,
    t.hrx_form_sla_breached_explain_what_happened,
    t.hrx_form_why_was_sla_breached,
    dar.deel_advance_decision,
    dar.poa_decision,
    dar.eor_quote_decision,
    dar.product_area,
    dar.request_type,
    rci.last_chat_load_root_cause,
    rci.root_cause_team,
    iff(rci.root_cause_domain_mapping = 'Payroll Calulations', 'Payroll Calculations', rci.root_cause_domain_mapping) as custom_domain,
    rci.domain_product_team_mapping,
    rci.program_mapping,
    jid.team_owning_the_request as jira_escalated_team_owner,
    iff(jid.has_jira_l4_escalation >= 1 and t.jira_escalated_at is not null, true, false) as is_escalated_to_jira_eng_l3,
    coalesce(t.custom_root_cause_support, ti.custom_root_cause_support) as custom_root_cause_support,
    ti2.status as escalated_side_ticket_status,
    ti2.priority as escalated_side_ticket_priority,
    zdu.name as escalated_ticket_assignee,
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
    ti3.handoff_destination as escalated_ticket_handoffed_to,
    ti3.priority as ticket_escalated_from_priority,
    rpt.requester_previous_ticket_recipient,

    -- Numerics
    t.advance_amount,
    t.escalator_age,
    t.first_assignee_age,
    t.time_from_created_to_now_business_hours,
    t.time_from_created_to_now_hours,
    t.ai_sentiment_comment_count,
    tsd.hold_status_duration_hours,
    tr.times_reopened,
    tc.number_of_comments,
    tc.number_of_ex_comments,
    l2e.times_l2_escalated,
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
    t.is_custom_jira_active_,
    t.is_submitter_agent,
    t.inbound_or_outbound,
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
    t.tags_escalated_to_phone_support,
    t.tags_2fa_call_back,
    t.tags_enterprise,
    t.ih_reason_coaching_opportunity,
    t.ih_reason_enablement_opportunity,
    t.incorrect_level_raise_reason,
    t.long_process_category,
    t.long_process_team,
    t.tagged_pod,
    t.ticket_absorbed_by,
    t.is_handoff_breached,
    t.is_internally_breached,
    t.is_externally_breached,
    t.is_extendedly_breached,
    t.is_l2_handoff_confirmed,
    t.was_first_assigned_to_platform_and_internally_escalated,
    t.was_manager_involved,
    t.is_the_employee_client_flagging_a_delay_or_error_on_a_payslip_or_payment,
    iff(dar.deel_advance_decision ilike '%approved%', true, false) as is_deel_advance_approved,
    iff(dar.poa_decision ilike '%approved%', true, false) as is_poa_approved,
    iff(dar.eor_quote_decision ilike '%approved%', true, false) as is_eor_quote_approved,
    iff(t.tags_deescalate_to_support = true or jid.was_incorrectly_escalated = 'true', true, false) as was_incorrectly_escalated,
    iff(t.status = 'hold' and jid.zd_has_active_jira_issues = 0, true, false) as zd_on_hold_with_jira_escalated_already_closed,
    iff(t.created_at between eodi.created_at and coalesce(eodi.deel_countersigned_ea_timestamp, eodi.updated_at), true, false)
        as is_submitted_during_employee_onboarding,
    ab.enduser_abandoned_after_5m_frt,
    case
        when t.handoff_destination is not null and t.last_handoff_at < (current_timestamp() - interval '27 hours') and tsd.hold_status_duration_hours > 24 then true   --27hs cause of GMT time
    end as is_delayed_handoff,
    case
        when
            t.form_name = 'Support Internal requests'
            and iff(ti.tags_deescalate_to_support = true or jid.was_incorrectly_escalated = 'true', true, false)
            then true
    end as original_ticket_was_incorrectly_escalated,
    iff(ame.count_agent_work_time_breach > 0, true, false) as is_resolution_sla_breached,
    iff(ame.count_requester_wait_time_breach > 0, true, false) as is_requester_wait_time_sla_breached,
    iff(ame.count_first_reply_time_breach > 0, true, false) as is_first_reply_sla_breached,
    iff(ame.count_next_reply_time_breach > 0, true, false) as is_next_reply_sla_breached,
    iff(ame.count_periodic_update_time_breach > 0, true, false) as is_periodic_update_time_sla_breached,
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
    rpt.requester_previous_ticket_has_autoclosed_tag,

    -- Dates
    t.internal_help_requester_cohort,
    t.internal_help_requester_cohort_starting_flag,
    t.internal_help_requester_cohort_flag,
    t.escalator_cohort,
    t.escalator_cohort_starting_flag,
    t.escalator_cohort_flag,
    t.first_assignee_cohort,
    t.first_assignee_cohort_starting_flag,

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
    --t.tag_l2_confirmed_at,
    t.tag_platform_project_at,
    t.tag_dsat_no_involvement_at,
    t.tag_dsat_remediation_at,
    t.tag_l1_incorrect_level_raise_at,
    t.tag_escalated_to_phone_support_at,
    t.tag_l1_incident_at,
    t.tag_l1_incident_reviewed_at,
    rpt.requester_previous_ticket_created_at,

    t.first_escalated_at,

    lc.last_agent_comment_created_at,
    lc.last_requestor_comment_created_at,
    lc.last_employee_experience_comment_created_at,
    lc.last_payroll_comment_created_at,
    lc.last_customer_support_comment_created_at,
    rci.last_root_cause_date,
    ti3.created_at as ticket_escalated_from_created_at,
    ame.agent_work_time_breached_at,
    ame.requester_wait_time_breached_at,
    ame.first_reply_time_breached_at,
    ame.next_reply_time_breached_at,
    ame.periodic_update_time_breached_at,
    ucab.first_status_update_after_breach_at,
    ucab.first_comment_after_breach_at,


    -- Semi-structured data



    ---Simplesat CX & ZD integration   --- ver si despues puedo mover a tabla intermedia de CSATS
    coalesce(ur5.name, ur3.name, ur2.name, t.custom_agent_owning_csat) as custom_agent_owning_csat,
    coalesce(ur5.support_team_lead, ur3.support_team_lead, ur2.support_team_lead) as csat_agent_team_lead,
    coalesce(ur5.pod_affiliation, ur3.pod_affiliation, ur2.pod_affiliation) as csat_agent_pod,
    coalesce(ur5.user_age, ur3.user_age, ur2.user_age) as csat_agent_age,
    coalesce(ur5.agent_cohort, ur3.agent_cohort, ur2.agent_cohort) as csat_agent_cohort,
    coalesce(ur5.agent_cohort_starting_flag, ur3.agent_cohort_starting_flag, ur2.agent_cohort_starting_flag) as csat_cohort_starting_flag,
    iff(t.created_at > coalesce(ur5.agent_cohort_starting_flag, ur3.agent_cohort_starting_flag, ur2.agent_cohort_starting_flag), true, false)
        as csat_agent_cohort_flag,
    coalesce(cocx.csat_reason, cocx2.csat_reason, ss.agent_csta_reason, t.custom_csat_reason) as custom_csat_reason,
    coalesce(ss.agent_resolution, t.custom_agent_resolution) as custom_agent_resolution,
    coalesce(cocx.csat_other_feedback, cocx2.csat_other_feedback, ss.other_feedback, t.custom_other_feedback) as custom_other_feedback,
    coalesce(cocx.csat_followup_answer, cocx2.csat_followup_answer, ss.follow_up_answer, t.custom_agent_csat_followup) as custom_agent_csat_followup,
    iff(
        t.last_group_category_ever in ('L1 Support', 'L2 Support'),
        coalesce(cocx.csat_score, cocx2.csat_score, ss.agent_csat_score, t.custom_agent_csat_score), null
    ) as cx_csat_score,
    coalesce(cocx.resolution_question1_seen, cocx2.resolution_question1_seen) as resolution_question1_seen,
    coalesce(cocx.resolution_question1_answer, cocx2.resolution_question1_answer) as resolution_question1_answer,
    coalesce(cocx.resolution_question2_seen, cocx2.resolution_question2_seen) as resolution_question2_seen,
    coalesce(cocx.resolution_question2_answer, cocx2.resolution_question2_answer) as resolution_question2_answer,
    iff(
        cx_csat_score is not null,
        coalesce(t.tag_agent_csat_at, cocx.created_at, cocx2.created_at),
        null
    ) as cx_csat_inserted_at,
    case
        when coalesce(cocx.csat_status, cocx2.csat_status, cohrx.csat_status, cohrx2.csat_status) is not null then 'Cohere'
        when coalesce(ss.agent_csat_score, sshrx.agent_csat_score) is not null then 'Simplesat'
        when t.custom_agent_csat_score is not null then 'Zendesk'
    end as csat_source,
    coalesce(cocx.csat_status, cocx2.csat_status) as cohere_csat_status,
    coalesce(cocx.channel, cocx2.channel) as cohere_channel,
    coalesce(cocx.enduser_profile_type, cocx2.enduser_profile_type) as cohere_enduser_profile_type,

    ---Simplesat L2 (HRX/Payroll) & ZD integration
    iff(
        t.last_group_category_ever not in ('L1 Support', 'L2 Support'),
        coalesce(cohrx.csat_score, cohrx2.csat_score, sshrx.agent_csat_score, t.custom_agent_csat_score), null
    ) as l2_csat_score,
    coalesce(cohrx.csat_followup_answer, cohrx2.csat_followup_answer, sshrx.follow_up_answer) as l2_csat_follow_up_answer,
    coalesce(ur6.name, sshrx.ticket_team_member_name) as l2_csat_agent_name,
    coalesce(ur6.email, sshrx.ticket_team_member_email) as l2_csat_agent_email,
    iff(l2_csat_score is not null, coalesce(t.tag_agent_csat_at, cohrx.created_at, cohrx2.created_at, sshrx.survey_created_at), null)
        as l2_csat_inserted_at


from
    zd_tickets as t
    left join deel_decision_on_root_cause as dar
        on t.ticket_id = dar.ticket_id
    left join last_comment as lc
        on t.ticket_id = lc.ticket_id
    left join {{ ref('int_simplesat__cx_csat_surveys') }} as ss
        on t.ticket_id::string = ss.external_id::string
    left join {{ ref('int_simplesat__hrx_csat_surveys') }} as sshrx
        on t.ticket_id::string = sshrx.external_id::string
    left join {{ ref('int_zendesk_support_deel__users') }} as ur2
        on t.custom_agent_owning_csat_id = ur2.user_id
    left join {{ ref('int_zendesk_support_deel__users') }} as ur3
        on ss.ticket_team_member_email = ur3.email
    left join {{ ref('int_zendesk_support_deel__tickets_abandoned_chats') }} as ab
        on t.ticket_id = ab.ticket_id
    left join {{ ref('int_zendesk_support_deel__tickets_status_duration') }} as tsd
        on t.ticket_id = tsd.ticket_id
    left join {{ ref('int_zendesk_support_deel__root_cause_mapping') }} as rci
        on t.ticket_id = rci.ticket_id
    left join zd_all_metrics_events as ame
        on t.ticket_id = ame.ticket_id
    left join eor_onboarding_dimensions as eodi --Join for employee onboarding dashboard - inbound email
        on t.submitter_email = eodi.invited_employee_email and t.inbound_or_outbound = 'inbound'
    left join zd_tickets as ti
        on t.internal_request_original_ticket_id = ti.ticket_id
    left join zd_tickets as ti2
        on t.escalated_side_ticket = ti2.ticket_id
    left join zd_users as zdu
        on ti2.assignee_id = zdu.user_id
    left join zd_tickets as ti3
        on t.custom_ticket_escalated_from = ti3.ticket_id
    left join zd_jira_datapoints as jid
        on coalesce(ti.ticket_id, t.ticket_id) = jid.ticket_id
    left join {{ ref('int_heap_cohere_deel__csat_events') }} as cocx
        on
            t.ticket_id = cocx.zendesk_ticket_id
            and cocx.csat_category = 'cx'
    left join {{ ref('int_amplitude_cohere_deel__csat_events') }} as cocx2
        on
            t.ticket_id = cocx2.zendesk_ticket_id
            and cocx2.csat_category = 'cx'
    left join {{ ref('int_heap_cohere_deel__csat_events') }} as cohrx
        on
            t.ticket_id = cohrx.zendesk_ticket_id
            and cohrx.csat_category = 'hrx'
    left join {{ ref('int_amplitude_cohere_deel__csat_events') }} as cohrx2
        on
            t.ticket_id = cohrx2.zendesk_ticket_id
            and cohrx2.csat_category = 'hrx'
    left join zd_users as ur5
        on coalesce(cocx.agent_email, cocx2.agent_email) = ur5.email
    left join zd_users as ur6
        on coalesce(cohrx.agent_email, cohrx2.agent_email) = ur6.email
    left join count_reopens as tr
        on t.ticket_id = tr.ticket_id
    left join count_comments as tc
        on t.ticket_id = tc.ticket_id
    left join count_l2_escalated_tickets as l2e
        on t.ticket_id = l2e.ticket_id
    left join agents_filling_in_ticket as afi
        on t.ticket_id = afi.ticket_id
    left join zd_users as ur7
        on
            ur7.user_id
            = coalesce(
                afi.agent_filling_difficulty,
                afi.agent_filling_feedback,
                afi.agent_filling_if_article,
                afi.agent_filling_article_link,
                afi.agent_filling_screemsharing
            )
    left join zd_users as ur8
        on afi.agent_assigned_atm_incident_raised = ur8.user_id
    left join fintech_first_reply as ffr
        on t.ticket_id = ffr.ticket_id
    left join zd_users as ur9
        on ffr.fintech_frt_user_id = ur9.user_id
    left join requester_previous_ticket as rpt
        on t.ticket_id = rpt.ticket_id
    left join first_status_update__and_comment_after_breach as ucab
        on t.ticket_id = ucab.ticket_id
