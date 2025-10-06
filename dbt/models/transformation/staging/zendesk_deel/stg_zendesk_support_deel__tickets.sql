-- stg_zendesk_support_deel__tickets.sql

{{ config(
    materialized = 'view',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with final as (
    select
        -- IDs
        tic.id as ticket_id,
        tic.assignee_id,
        tic.brand_id,
        tic.external_id,
        tic.forum_topic_id,
        tic.group_id,
        tic.organization_id,
        tic.custom_admin_organization_id as admin_organization_id,
        tic.requester_id,
        tic.problem_id,
        tic.submitter_id,
        tic.ticket_form_id,
        tic.via_source_from_id,
        tic.custom_sunshine_user_id as sunshine_user_id,
        tic.custom_sunshine_conversation_id as sunshine_conversation_id,
        tic.custom_ex_escalated_ticket as ex_escalated_ticket_id,
        tic.custom_ticket_escalated_from as escalated_from_ticket_id,
        tic.custom_transferred_l_2_ticket_id as transferred_from_ticket_id,
        tic.via_followup_source_id as follow_up_from_ticket_id,
        tic.custom_fin_crime_escalated_ticket as fin_crime_escalated_ticket_id,
        tic.custom_payroll_escalated_ticket as payroll_escalated_ticket_id,
        tic.custom_legal_escalated_ticket as legal_escalated_ticket_id,
        tic.custom_mobility_escalated_ticket as mobility_escalated_ticket_id,
        tic.custom_global_payroll_escalated_ticket as global_payroll_escalated_ticket_id,
        tic.custom_escalator_id as escalator_user_id,
        tic.custom_side_ticket_id as side_ticket_id,
        try_to_number(tic.custom_deel_ai_conversation_id) as deel_ai_conversation_id,
        tic.custom_zowie_conversation_id as zowie_conversation_id,
        coalesce(
            tic.custom_contract_oid, regexp_substr(tic.custom_contract_url, 'https://admin\.deel\.network/contracts/(.*?)/details', 1, 1, 'e', 1)
        ) as contract_oid,
        tic.custom_entity_id as entity_id,

        -- Strings
        tic.description,
        tic.priority,
        tic.recipient as recipient_email,
        tic.status,
        tic.subject,
        tic.type,
        tic.url,
        tic.via_channel,
        tic.via_source_from_title,
        tic.via_source_rel as relationship_to_source,
        tic.custom_root_cause_employee_experience_ as root_cause_employee_experience,
        tic.custom_root_cause_support, -- this is used in many places downstream, will update name separately
        tic.custom_ticket_root_cause_app_new_root_cause_test_ as root_cause_selector_app,
        tic.custom_role as user_role_in_admin,
        tic.custom_issue_type as issue_type,
        tic.custom_manual_kyc_root_cause as manual_kyc_root_cause,
        tic.custom_new_kyc_request_root_cause as new_kyc_request_root_cause,
        tic.custom_country as requester_country,
        tic.custom_employee_country as employee_country,
        split_part(tic.custom_employee_country_enterprise_, '_clone', 1) as employee_country_enterprise,
        tic.custom_support_internal_help_request_type as support_internal_help_request_type,
        tic.custom_team as opening_team_identity,
        tic.custom_what_is_your_request_or_inquiry_related_to_ as what_is_your_request_or_inquiry_related_to,
        tic.custom_what_is_the_target_pod_ as what_is_the_target_pod,
        tic.custom_why_did_the_user_reach_out as why_did_the_user_reach_out,
        tic.custom_agent_owning_csat_id as csat_owner_agent_id,
        tic.custom_agent_owning_csat as csat_owner_agent_name,
        tic.custom_csat_reason as csat_reason,
        tic.custom_agent_resolution as agent_resolution,
        tic.custom_other_feedback as other_feedback,
        tic.custom_agent_csat_followup as agent_csat_followup,
        iff(split_part(tic.custom_agent_csat_score, 'agent_csat_', 2) = '', null, split_part(tic.custom_agent_csat_score, 'agent_csat_', 2))
            as agent_csat_score,
        tic.custom_deel_cs_csat_score as deel_cs_csat_score,
        tic.custom_agent_empathy_score as agent_empathy_score,
        tic.custom_csat_answer_1 as csat_answer1,
        tic.custom_csat_answer_2 as csat_answer2,
        tic.custom_csat_additional_feedback as csat_additional_feedback,
        tic.custom_entry_point as entry_point,
        tic.custom_domain, -- this is used in many places downstream, will update name separately
        nullif(tic.custom_product_team, 'contracts_contractor_of_record_product_team') as custom_product_team, -- this is used in many places downstream, will update name separately
        tic.custom_internal_help_reason as internal_help_reason,
        tic.custom_why_sla_missed_ as why_sla_missed,
        tic.custom_what_is_the_issue_about_ as what_is_the_issue_about_techops,
        tic.custom_please_provide_a_one_liner_about_the_core_issue_reported as explain_the_core_issue_reported_techops,
        tic.custom_od_article_efficiency as od_article_efficiency,
        case
            when tic.custom_how_easy_difficult_was_this_to_handle_ = 'ticket_very_easy' then '1 - very easy'
            when tic.custom_how_easy_difficult_was_this_to_handle_ = 'ticket_easy' then '2 - easy'
            when tic.custom_how_easy_difficult_was_this_to_handle_ = 'ticket_neutral' then '3 - neutral'
            when tic.custom_how_easy_difficult_was_this_to_handle_ = 'ticket_difficult' then '4 - difficult'
            when tic.custom_how_easy_difficult_was_this_to_handle_ = 'ticket_very_difficult' then '5 - very difficult'
        end as how_easy_difficult_was_this_to_handle,
        tic.custom_agent_feedback as agent_feedback,
        case
            when tic.custom_is_there_a_relevant_open_deel_article_ = 'open_deel_used_yes' then 'Yes'
            when tic.custom_is_there_a_relevant_open_deel_article_ = 'open_deel_used_no' then 'No'
        end as is_there_a_relevant_open_deel_article,
        case
            when tic.custom_is_the_relevant_information_available_in_open_deel_ = 'open_deel_used_yes' then 'Yes'
            when tic.custom_is_the_relevant_information_available_in_open_deel_ = 'open_deel_used_no' then 'No'
            when
                tic.custom_is_the_relevant_information_available_in_open_deel_ = 'open_deel_used_yes_but_needs_improvement'
                then 'Yes, but needs improvement'
            when
                tic.custom_is_the_relevant_information_available_in_open_deel_ = 'open_deel_used_no_but_available_in_slack'
                then 'No, but available in Slack'
        end as is_the_relevant_information_available_in_open_deel,
        case
            when tic.custom_would_you_suggest_adding_it_in_open_deel_ = 'yes_knowledgebase_impact' then 'Yes'
            when tic.custom_would_you_suggest_adding_it_in_open_deel_ = 'no_knowledgebase_impact' then 'No'
        end as would_you_suggest_adding_it_in_open_deel,
        tic.custom_link_to_open_deel_article_used as link_to_open_deel_article_used,
        case
            when tic.custom_was_screen_sharing_used_ = 'open_replay_yes' then 'Yes'
            when tic.custom_was_screen_sharing_used_ = 'open_replay_no' then 'No'
        end as was_screen_sharing_used,
        case
            when extract('minute', tic.created_at) >= 30 then time(date_trunc('hour', tic.created_at)) + interval '30 minute'
            else time(date_trunc('hour', tic.created_at))
        end as created_half_interval,
        case
            when datediff('day', tic.created_at, current_date()) > 30 then ' 30 days +'
            else to_char(tic.created_at, 'yyyy-mm-dd')
        end as created_date_category,
        coalesce(
            tic.custom_ex_escalated_ticket, tic.custom_fin_crime_escalated_ticket, tic.custom_payroll_escalated_ticket,
            tic.custom_payroll_escalated_ticket, tic.custom_legal_escalated_ticket, tic.custom_mobility_escalated_ticket,
            tic.custom_ticket_escalated_from
        ) as escalated_side_ticket_id,
        tic.custom_timezone as timezone,
        tic.custom_destination_country as destination_country,
        tic.custom_incident_type as incident_type,
        tic.custom_reason_for_incident_action as reason_for_incident_and_action,
        tic.custom_incident_comment as incident_comment,
        tic.custom_what_action_is_required_from_payroll_ as what_action_is_required_from_payroll,
        tic.custom_please_choose_the_stakeholder as choose_the_stakeholder,
        tic.custom_ai_sentiment as zd_app_ai_sentiment,
        tic.custom_ai_sentiment_reasoning as zd_app_ai_sentiment_reasoning,
        tic.custom_ai_summary as zd_app_ai_summary,
        nullif(tic.custom_vensure_issue_reporter_name_and_department, '') as vensure_issue_reporter_name_and_department,
        nullif(tic.custom_vensure_escalation_topic, '') as vensure_escalation_topic,
        nullif(tic.custom_vensure_issue_urgency, '') as vensure_issue_urgency,
        tic.custom_reason_for_fast_lane as reason_for_fast_lane,
        nullif(tic.custom_proactive_call_rejection_reason, '') as proactive_call_rejection_reason,
        nullif(tic.custom_proactive_call_rejection_reason_other_, '') as proactive_call_rejection_reason_other,
        iff(tic.custom_is_this_a_long_process_ = false, null, tic.custom_long_process) as manual_long_process_category,
        tic.custom_credit_control_reason as credit_control_reason,
        tic.custom_long_process_tracker_status as long_process_tracker_status,
        tic.custom_long_process_tracker_workbench_link_create_and_paste_ as long_process_workbench_tracker_value,
        nullif(tic.custom_long_process_sla_business_days, '') as long_process_sla_business_days,
        tic.custom_hofy_product_area as hofy_product_area,
        iff(
            tic.custom_was_the_variance_report_used_ = 'variance_used',
            true,
            false
        ) as g2n_was_the_variance_report_used,
        nullif(tic.custom_why_do_we_still_need_to_escalate_, '') as g2n_why_do_we_still_need_to_escalate,
        nullif(tic.custom_what_was_the_reason_provided_, '') as g2n_what_was_the_reason_provided,
        nullif(tic.custom_have_you_been_overpaid_or_underpaid_, '') as g2n_have_you_been_overpaid_or_underpaid,
        tic.custom_decline_reason as escalation_decline_reason,
        nullif(tic.custom_outbound_inbound, '') as outbound_inbound,
        tic.custom_escalation_macro_type as escalation_macro_type,
        tic.custom_fin_tech_client_invoices_and_client_payments_escalation_type as fintech_escalation_type,
        tic.custom_success_scale_request_type as success_scale_pooled_request_type,
        tic.custom_case_link as mobility_case_link,
        tic.custom_link_to_slack_message as link_to_slack_message,

        -- Numerics
        tic.custom_ai_sentiment_comment_count as zd_app_ai_sentiment_comment_count,
        tic.custom_time_spent_last_update_sec_ as seconds_spent_on_last_ticket_update,
        tic.custom_total_time_spent_sec_ as total_seconds_spent_on_ticket,

        -- Booleans
        tic.allow_channelback as is_allow_channelback,
        tic.has_incidents,
        tic.is_public,
        tic.custom_jira_active_ as is_jira_active,
        tic.custom_manager_involved as was_manager_involved,
        tic.custom_manager_reviewed as has_manager_reviewed,
        tic.custom_is_this_a_long_process_ as is_this_a_long_process,
        tic.custom_ai_urgency_check as zd_app_ai_urgency_check,
        tic.custom_ai_urgency_comment_posted as zd_app_ai_urgency_comment_posted,
        tic.custom_ticket_in_ai_urgency_detector_flow as zd_app_ai_urgency_detector_flow,
        tic.custom_ae_leading_convo as is_ae_leading_the_convo,
        case
            when tic.custom_is_the_employee_client_flagging_a_delay_or_error_on_a_payslip_or_payment_ = 'potential_payroll_qa_error' then true
            when tic.custom_is_the_employee_client_flagging_a_delay_or_error_on_a_payslip_or_payment_ = 'no_potential_payroll_qa_error' then false
            when tic.custom_is_the_employee_client_flagging_a_delay_or_error_on_a_payslip_or_payment_ = '' then null
        end as is_the_employee_client_flagging_a_delay_or_error_on_a_payslip_or_payment,
        case
            when tic.custom_do_you_think_this_ticket_can_be_handled_by_the_support_team_ = 'can_ticket_be_handled_by_support_yes' then true
            when tic.custom_do_you_think_this_ticket_can_be_handled_by_the_support_team_ = 'can_ticket_be_handled_by_support_no' then false
        end as can_be_handled_by_the_support_team,
        iff(tic.custom_long_process_tracker_workbench_link_create_and_paste_ like 'https://admin.deel.network/ops-workbench/%', true, false)
            as is_long_process_workbench_link_valid,

        -- Dates

        -- Timestamps
        tic.created_at,
        tic.due_at,
        tic.updated_at

        -- Semi-structured data

    from
        {{ source('zendesk_support', 'ticket') }} as tic
    where tic.group_id != '30465450505617' -- removing internal equity tickets until access is removed from connector directly

)

select *
from final
