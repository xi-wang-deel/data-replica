# stg_zendesk_support_deel__tickets

## IDs
{% docs stg_zendesk_support_deel__tickets__ticket_id %}
Primary key. Automatically assigned when the ticket is created.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__assignee_id %}
ID of the agent assigned to the ticket.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__brand_id %}
ID of the brand associated with the ticket.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__external_id %}
External ID associated with the ticket (if any).
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__forum_topic_id %}
ID of the forum topic linked to the ticket.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__group_id %}
ID of the group handling the ticket.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__organization_id %}
ID of the organization associated with the ticket.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__admin_organization_id %}
ID of the admin organization linked to the ticket.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__requester_id %}
ID of the user who requested the ticket.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__problem_id %}
ID of the problem linked to the ticket.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__submitter_id %}
ID of the user who submitted the ticket.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__ticket_form_id %}
ID of the ticket form used.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__via_source_from_id %}
ID of the source from which the ticket was submitted.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__sunshine_user_id %}
ID of the Sunshine user linked to the ticket.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__sunshine_conversation_id %}
ID of the Sunshine conversation associated with the ticket.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__ex_escalated_ticket_id %}
ID of the ticket escalated previously (if any).
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__escalated_from_ticket_id %}
ID of the ticket from which this ticket was escalated.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__transferred_from_ticket_id %}
ID of the ticket from which this ticket was transferred.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__follow_up_from_ticket_id %}
ID of the ticket from which this ticket is a follow-up.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__fin_crime_escalated_ticket_id %}
ID of the ticket escalated for financial crime issues.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__payroll_escalated_ticket_id %}
ID of the ticket escalated for payroll issues.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__legal_escalated_ticket_id %}
ID of the ticket escalated for legal issues.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__mobility_escalated_ticket_id %}
ID of the ticket escalated for mobility issues.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__global_payroll_escalated_ticket_id %}
ID of the ticket escalated for global payroll issues.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__escalator_user_id %}
ID of the user who escalated the ticket.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__side_ticket_id %}
ID of the side ticket linked to this ticket.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__deel_ai_conversation_id %}
ID of the Deel AI conversation associated with the ticket.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__zowie_conversation_id %}
ID of the Zowie conversation associated with the ticket.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__contract_oid %}
Unique identifier for the contract associated with the ticket.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__entity_id %}
Unique identifier for the entity (e.g., company or organization) associated with the ticket.
{% enddocs %}

## Strings

{% docs stg_zendesk_support_deel__tickets__description %} 
Read-only first comment on the ticket. When creating a ticket, use comment to set the description.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__priority %} 
The urgency with which the ticket should be addressed. Allowed values are "urgent", "high", "normal", or "low".
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__recipient_email %} 
The original recipient e-mail address of the ticket. Notification emails for the ticket are sent from this address.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__status %} 
The state of the ticket. Allowed values are "new", "open", "pending", "hold", "solved", or "closed".
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__subject %} 
The value of the subject field for this ticket.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__type %} 
The type of this ticket. Allowed values are "problem", "incident", "question", or "task".
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__url %} 
The API URL of this ticket.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__via_channel %} 
Contact entry point, how the requester reached out (e.g., internal form, chat, email).
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__via_source_from_title %} 
Source from detail — not currently used in our organization.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__relationship_to_source %} 
Relationship to source:
1. follow_up
2. ticket_sharing
3. inbound
4. web_widget
5. outbound
6. voicemail
7. help_center
8. mobile
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__root_cause_employee_experience %} 
Custom root cause tag for employee experience.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__custom_root_cause_support %} 
Custom root cause tag for Customer Support.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__root_cause_selector_app %} 
Root cause selected by agents using the dedicated Zendesk app.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__user_role_in_admin %} 
Custom tag to identify users' profile from admin.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__issue_type %} 
Detail about type of issue (question, task, problem, n/a).
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__manual_kyc_root_cause %} 
Shows the manually inserted KYC root cause.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__new_kyc_request_root_cause %} 
Shows the new KYC root cause.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__requester_country %} 
Shows the country linked to the requester.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__employee_country %} 
Shows the country linked to the employee raising the ticket (HRX field).
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__employee_country_enterprise %} 
Shows the country linked to the employee raising the ticket (Enterprise/HRX field).
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__support_internal_help_request_type %} 
Shows the internal help request type:
1. escalation
2. reassignment_request
3. takeover
4. fast_lane
5. assistance_request
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__opening_team_identity %} 
Shows the team who opened the ticket:
1. finance
2. fincrime
3. onboarding
4. operations
5. other_team
6. product
7. sales
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__what_is_your_request_or_inquiry_related_to %} 
Shows the inquiry type.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__what_is_the_target_pod %} 
Indicates the agent requested to transfer the ticket to this POD.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__why_did_the_user_reach_out %} 
Shows the user reason to reach out:
1. client_preferred_to_connect_with_me
2. bad_experience_with_support
3. i_need_support
4. irregular_urgent_matter
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__csat_owner_agent_id %} 
Agent ID receiving the CSAT.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__csat_owner_agent_name %} 
Agent receiving the CSAT.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__csat_reason %} 
CSAT feedback.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__agent_resolution %} 
CSAT resolution feedback.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__other_feedback %} 
CSAT other feedback.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__agent_csat_followup %} 
CSAT follow-up feedback.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__agent_csat_score %} 
CSAT score.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__deel_cs_csat_score %} 
Internal CSAT score.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__agent_empathy_score %} 
CSAT empathy score.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__csat_answer1 %} 
Captures the CSAT first answer related to the main driver for the score.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__csat_answer2 %} 
Captures the CSAT second answer related to the main driver for the score.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__csat_additional_feedback %} 
CSAT free-text additional feedback.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__entry_point %} 
The method by which the ticket was created in Zendesk, indicating the source or channel used (e.g., email, web form, API, chat, phone).
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__custom_domain %} 
Shows the domain associated to the root cause.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__custom_product_team %} 
Shows the product team associated with the root cause & domain.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__internal_help_reason %} 
Shows the reason for asking internal help.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__why_sla_missed %} 
Indicates reason why SLA was missed.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__what_is_the_issue_about_techops %} 
Primary reason for a TechOps-related Zendesk support ticket submitted through the TechOps form.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__explain_the_core_issue_reported_techops %} 
Explanation of the TechOps issue reported to give more context.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__od_article_efficiency %} 
Used for OKR tracking to ensure that >80% of KB articles are linked to Zendesk tickets.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__how_easy_difficult_was_this_to_handle %} 
Indicates agent input of ticket difficulty.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__agent_feedback %} 
Agent input on an internal process question.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__is_there_a_relevant_open_deel_article %} 
Agent input if there is any OpenDeel article related to the request.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__is_the_relevant_information_available_in_open_deel %} 
Agent input if there is any OpenDeel article with the relevant information related to the request.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__would_you_suggest_adding_it_in_open_deel %} 
Agent input if a relevant OpenDeel article should be added.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__link_to_open_deel_article_used %} 
Link to the OpenDeel article used by the agent.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__was_screen_sharing_used %} 
Indicates if screen sharing was used during ticket handling.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__created_half_interval %} 
Half-interval time when the ticket was created.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__created_date_category %} 
Categorization of ticket creation date.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__escalated_side_ticket_id %} 
ID of the escalated side ticket.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__timezone %} 
Timezone of the ticket requester.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__destination_country %} 
Destination country for the ticket.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__incident_type %} 
Type of incident reported in the ticket.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__reason_for_incident_and_action %} 
Reason for the incident and actions taken.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__incident_comment %} 
Comment describing the incident.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__what_action_is_required_from_payroll %} 
Action required from payroll team.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__choose_the_stakeholder %} 
Stakeholder associated with the ticket.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__zd_app_ai_sentiment %} 
AI-detected sentiment from Zendesk app.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__zd_app_ai_sentiment_reasoning %} 
Reasoning behind AI-detected sentiment.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__zd_app_ai_summary %} 
AI-generated summary from Zendesk app.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__vensure_issue_reporter_name_and_department %} 
Vensure issue reporter name and department.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__vensure_escalation_topic %} 
Vensure escalation topic.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__vensure_issue_urgency %} 
Urgency of the Vensure issue.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__reason_for_fast_lane %} 
Reason for fast lane request.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__proactive_call_rejection_reason %} 
Reason for rejecting a proactive call.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__proactive_call_rejection_reason_other %} 
Other reason for rejecting a proactive call.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__manual_long_process_category %} 
Manual long process category.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__credit_control_reason %} 
Reason for credit control ticket.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__long_process_tracker_status %} 
Status of long process tracker.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__long_process_workbench_tracker_value %} 
Value from long process workbench tracker.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__long_process_sla_business_days %} 
SLA in business days for long processes.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__hofy_product_area %} 
Hofy product area associated with the ticket.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__g2n_was_the_variance_report_used %} 
Indicates if the G2N variance report was used.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__g2n_why_do_we_still_need_to_escalate %} 
Reason for still needing escalation in G2N.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__g2n_what_was_the_reason_provided %} 
Reason provided in G2N escalation.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__g2n_have_you_been_overpaid_or_underpaid %} 
Indicates if overpaid or underpaid in G2N.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__escalation_decline_reason %} 
Reason for declining escalation.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__outbound_inbound %} 
Indicates whether ticket was outbound or inbound.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__escalation_macro_type %} 
Type of escalation macro used.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__fintech_escalation_type %} 
Type of fintech escalation.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__success_scale_pooled_request_type %} 
Success scale pooled request type.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__mobility_case_link %} 
Link to mobility case related to the ticket.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__link_to_slack_message %} 
Link to Slack conversation related to the ticket.
{% enddocs %}


## Numerics
{% docs stg_zendesk_support_deel__tickets__zd_app_ai_sentiment_comment_count %}
Number of AI sentiment comments on the ticket.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__seconds_spent_on_last_ticket_update %}
Seconds spent on the last ticket update.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__total_seconds_spent_on_ticket %}
Total seconds spent on the ticket.
{% enddocs %}

## Booleans
{% docs stg_zendesk_support_deel__tickets__is_allow_channelback %}
Indicates if channelback is allowed on the ticket.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__has_incidents %}
Indicates if the ticket has associated incidents.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__is_public %}
Indicates if the ticket is public.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__is_jira_active %}
Indicates if the linked Jira ticket is active.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__was_manager_involved %}
Indicates if a manager was involved in the ticket.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__has_manager_reviewed %}
Indicates if a manager has reviewed the ticket.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__is_this_a_long_process %}
Indicates if the ticket is part of a long process.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__zd_app_ai_urgency_check %}
Indicates if AI urgency check was performed on the ticket.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__zd_app_ai_urgency_comment_posted %}
Indicates if an AI urgency comment was posted on the ticket.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__zd_app_ai_urgency_detector_flow %}
Indicates if the ticket went through the AI urgency detector flow.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__is_ae_leading_the_convo %}
Indicates if the AE is leading the conversation on this ticket.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__is_the_employee_client_flagging_a_delay_or_error_on_a_payslip_or_payment %}
Indicates if the employee/client is flagging a delay or error on a payslip or payment.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__can_be_handled_by_the_support_team %}
Indicates if the ticket can be handled by the support team.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__is_long_process_workbench_link_valid %}
Indicates if the long process workbench link is valid.
{% enddocs %}

## Timestamps
{% docs stg_zendesk_support_deel__tickets__created_at %}
Timestamp when the ticket was created.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__due_at %}
Timestamp when the ticket is due.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__updated_at %}
Timestamp when the ticket was last updated.
{% enddocs %}

