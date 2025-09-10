# stg_zendesk_support_deel__tickets

{% docs stg_zendesk_support_deel__tickets__ticket_id %} 
Primary key. Automatically assigned when the ticket is created
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__allow_channelback %} 
Is false if channelback is disabled, true otherwise. Only applicable for channels framework ticket
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__assignee_id %} 
The agent currently assigned to the ticket
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__brand_id %} 
Enterprise only. The id of the brand this ticket is associated with
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__created_at %} 
When this record was created
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__description %} 
Read-only first comment on the ticket. When creating a ticket, use comment to set the description.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__due_at %} 
If this is a ticket of type "task" it has a due date. Due date format uses ISO 8601 format.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__external_id %} 
An id you can use to link Zendesk Support tickets to local records
{% enddocs %}
 
{% docs stg_zendesk_support_deel__tickets__forum_topic_id %} 
The topic in the Zendesk Web portal this ticket originated from, if any. The Web portal is deprecated
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__group_id %} 
The group this ticket is assigned to
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__is_allow_channelback %} 
Is true if a ticket channelback is allowed. Otherwise, the value is false.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__has_incidents %} 
Is true if a ticket is a problem type and has one or more incidents linked to it. Otherwise, the value is false.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__is_public %} 
Is true if any comments are public, false otherwise
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__updated_at %} 
When this record last got updated
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__organization_id %} 
The organization of the requester. You can only specify the ID of an organization associated with the requester.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__admin_org_id %} 
Customfield that gets from ADMIN the requesters' organization ID.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__priority %} 
The urgency with which the ticket should be addressed. Allowed values are "urgent", "high", "normal", or "low".
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__problem_id %} 
For tickets of type "incident", the ID of the problem the incident is linked to
{% enddocs %}
          
{% docs stg_zendesk_support_deel__tickets__recipient_email %} 
The original recipient e-mail address of the ticket. Notification emails for the ticket are sent from this address
{% enddocs %}
          
{% docs stg_zendesk_support_deel__tickets__requester_id %} 
The user who requested this ticket
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__status %} 
The state of the ticket. Allowed values are "new", "open", "pending", "hold", "solved", or "closed".
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__subject %} 
The value of the subject field for this ticket
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__submitter_id %} 
The user who submitted the ticket. The submitter always becomes the author of the first comment on the ticket
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__ticket_form_id %} 
Enterprise only. The id of the ticket form to render for the ticket
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__type %} 
The type of this ticket. Allowed values are "problem", "incident", "question", or "task".
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__url %} 
The API url of this ticket
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__via_channel %} 
Contact entry point, how they reached out to us (Internal Form, Chat, etc.)
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__via_source_from_id %} 
Link to source
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__via_source_from_title %} 
Source from detail - not currently used in our organization
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__relationship_to_source %} 
Relationship to source:
1.follow_up
2.ticket_sharing
3.inbound
4.web_widget
5.outbound
6.voicemail
7.help_center
8.mobile
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__root_cause_employee_experience %} 
Custom root cause tag for employee experience
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__custom_root_cause_support %} 
Custom root cause tag for Customer Support
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__root_cause_selector_app %} 
Root cause selected by agents using the dedicated Zendesk app.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__user_role_in_admin %} 
Custom tag to identify users' profile from admin
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__is_jira_active %} 
If ticket is linked to a JIRA Issue is true. 
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__issue_type %} 
Detail about type of issue (question, task,  problem, n/a) 
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__entry_point %} 
The method by which the ticket was created in Zendesk, indicating the source or channel used to submit the ticket (e.g., email, web form, API, chat, phone, etc.)
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__manual_kyc_root_cause %} 
Shows the manually inserted kyc root cause 
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__requester_country %} 
Shows the country linked to the requester
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__new_kyc_request_root_cause %} 
Shows the new kyc root cause
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__sunshine_user_id %} 
Unique identifier for Zendesk Sunshine user
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__sunshine_conversation_id %} 
Unique identifier for Zendesk Sunshine conversation
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__employee_country %} 
Shows the country linked to the employee raising the ticket. Field for HRX
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__employee_country_enterprise %} 
Shows the country linked to the employee raising the ticket. Field for HRX
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__support_internal_help_request_type %} 
Shows the internal help request type:
1.escalation
2.reassignment_request
3.takeover
4.fast_lane
5.assistance_request
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__opening_team_identity %} 
Shows the team who opened the ticket:
1.finance
2.fincrime
3.onboarding
4.operations
5.other_team
6.product
7.sales
{% enddocs %}
          
{% docs stg_zendesk_support_deel__tickets__what_is_your_request_or_inquiry_related_to %} 
Shows the inquiry type
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__what_is_the_target_pod %} 
Custom Field named 'What is the Target POD?'. Indicates agent requested to transfer the ticket to this POD
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__why_did_the_user_reach_out %} 
Shows the user reason to reach out:
1.client_preferred_to_connect_with_me
2.bad_experience_with_support
3.i_need_support
4.irregular_urgent_matter
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__ex_escalated_ticket_id %} 
Shows the ex escalated side ticket id
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__escalated_from_ticket_id %} 
Shows the previous ticket id that originated the escalation
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__transferred_from_ticket_id %} 
Unique identifier of the ticket that this ticket was transferred from (ie. where this ticket originated from). Relevant for L2 to L2 transfers
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__follow_up_from_ticket_id %} 
Unique ID of the ticket that this ticket is a follow up from (ie. where this ticket originated from)
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__fin_crime_escalated_ticket_id %} 
Shows the fincrime escalated side ticket id
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__payroll_escalated_ticket_id %} 
Shows the payroll escalated side ticket id
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__legal_escalated_ticket_id %} 
Shows the legal escalated side ticket id
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__mobility_escalated_ticket_id %} 
Shows the moblity escalated side ticket id
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__global_payroll_escalated_ticket_id %} 
Shows the global payroll escalated side ticket id
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__side_ticket_id %} 
Shows the escalated side ticket id
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__deel_ai_conversation_id %} 
This field represents the unique identifier (ID) linking to the associated conversation in Deel AI for Zendesk tickets. It is used to track and reference specific conversations that have been taken place within the support process, ensuring that any related AI-driven interactions are correctly linked to the corresponding support ticket in Zendesk.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__zowie_conversation_id %} 
This field represents the unique identifier (ID) linking to the associated conversation in Zowie provider for Zendesk tickets. It is used to track and reference specific conversations that have been taken place within the support process, ensuring that any related Zowie interactions are correctly linked to the corresponding support ticket in Zendesk.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__escalator_user_id %} 
Shows the user id of the agent who escalated the ticket
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__custom_domain %} 
Shows the domain associated to the root cause
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__custom_product_team %} 
Shows the Product team associated to the root cause & domain
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__internal_help_reason %} 
Shows the reason for asking internal help
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__csat_owner_agent_id %} 
Agent_id receiving the CSAT
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__csat_owner_agent_name %} 
Agent receiving the CSAT
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__csat_reason %} 
CSAT feedback
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__agent_resolution %} 
CSAT resolution feedback
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__other_feedback %} 
CSAT other feedback
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__agent_csat_followup %} 
CSAT followup feedback
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__agent_csat_score %} 
CSAT Score
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__deel_cs_csat_score %} 
CSAT internal score
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__agent_empathy_score %} 
CSAT empathy score
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__csat_answer1 %} 
Captures the CSAT first answer related to the main driver for the score.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__csat_answer2 %} 
Captures the CSAT second answer related to the main driver for the score.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__csat_additional_feedback %} 
CSAT freetext additional feedback.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__was_manager_involved %} 
HRX Form to flag if Manager was Involved
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__has_manager_reviewed %} 
HRX Form to flag if Manager has reviewed
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__can_be_handled_by_the_support_team %} 
Determines whether the support team can resolve the ticket without further escalation. This field helps to route the ticket to the appropriate team if necessary.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__long_process_workbench_tracker_value %} 
Captures the specific value related to tracking long processes in workbench. It serves as a reference for monitoring and managing tickets that require extensive processing.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__long_process_sla_business_days %} 
Indicates the SLA assigned to the long process ticket in Business Days.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__hofy_product_area %} 
Hofy Groups use this field to identify the ticket Root Cause, similar to 'Root Cause - Support field' used accross L1/L2 tickets.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__g2n_was_the_variance_report_used %}
This field captures whether the variance report was utilized in handling the Zendesk support ticket. It is derived from the `custom_was_the_variance_report_used_` column, excluding null values.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__g2n_why_do_we_still_need_to_escalate %}
This field describes reasons for escalation, reflecting additional needs for escalation in handling Zendesk support tickets. Based on the `custom_why_do_we_still_need_to_escalate_` column, excluding null values.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__g2n_what_was_the_reason_provided %}
This field indicates reasons given for the support action taken on the ticket, with content derived from `custom_what_was_the_reason_provided_`, excluding null values.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__g2n_have_you_been_overpaid_or_underpaid %}
This field captures information on overpayment or underpayment issues reported, derived from the `CUSTOM_HAVE_YOU_BEEN_OVERPAID_OR_UNDERPAID_` column, excluding null values.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__long_process_tracker_status %} 
Indicates whether the ticket is being tracked in the workbench as part of a long process or explains why is not being tracked:

| Field Value                           | Description                                                                                     |
|---------------------------------------|-------------------------------------------------------------------------------------------------|
| tracker_was_productized_before        | Indicates that the tracker was productized before.                                               |
| case_too_short/edge_case              | The case is too short or is an edge case, so it's not being tracked in the workbench.            |
| workbench_tracker_created_and_linked  | The workbench tracker was created and linked to the ticket.                                      |
| tracker/template_in_progress          | The tracker or template is still in progress.                                                    |

{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__is_long_process_workbench_link_valid %} 
Indicates if the long process tracker workbench link field contains a valid URL that matches the expected format: 'https://admin.deel.network/ops-workbench/'.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__why_sla_missed %} 
Indicate reason why sla was missed
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__how_easy_difficult_was_this_to_handle %} 
Indicate agent input of ticket difficulty
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__agent_feedback %} 
Agents input on an internal process question
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__is_there_a_relevant_open_deel_article %} 
Agent input if there is any OpenDeel article related to the request 
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__is_the_relevant_information_available_in_open_deel %} 
Agent input if there is any OpenDeel article with the relevant information related to the request 
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__would_you_suggest_adding_it_in_open_deel %} 
Agent input if there is any OpenDeel article with the relevant information related to the request 
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__link_to_open_deel_article_used %} 
Link to OpenDeel article used
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__was_screen_sharing_used %} 
Agent input if screenshare was used with customer 
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__created_half_interval %} 
Half hour created at interval 
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__created_date_category %} 
Creadted Date Category
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__destination_country %} 
Destination country for mobility team
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__zd_app_ai_sentiment %} 
AI assigns a sentiment to the customer messages in the conversation
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__zd_app_ai_sentiment_reasoning %} 
AI assigns a reason for the sentiment it assigned to the customer messages in the conversation
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__zd_app_ai_summary %} 
AI summary of the overall ticket.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__reason_for_fast_lane %} 
Custom Reason to request Support Fast Lane help
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__proactive_call_rejection_reason %} 
Custom Field to explain the reason for rejecting the proactive call
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__proactive_call_rejection_reason_other %} 
Custom Field to explain the reason for rejecting the proactive call when choosing "Other"
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__zd_app_ai_sentiment_comment_count %} 
Number of customer Comments the AI analyzed to assign a Sentiment to the conversation. 
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__vensure_issue_reporter_name_and_department %} 
Vensure Form Customfield to identify Reporter & Department
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__vensure_escalation_topic %} 
Vensure Form Customfield to identify escalation topic
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__vensure_issue_urgency %} 
Vensure Form Customfield to identify issue urgency
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__credit_control_reason %} 
Custom field to identify the reason for credit control
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__incident_comment %} 
Custom field for the comment left about the incident
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__incident_type %} 
Custom field for the type of incident that occurred
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__escalated_side_ticket_id %} 
Unique ID of the escalated ticket
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__choose_the_stakeholder %} 
Custom field for the stakeholder indicated on the ticket
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__deel_advance_decision %} 
Custom field for the deel advance decision
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__hrx_form_sla_breached_explain_what_happened %} 
Custom field that explains what happened when the HRX form SLA was breached
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__hrx_form_why_was_sla_breached %} 
Custom field that explains why the HRX form SLA was breached
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__is_the_employee_client_flagging_a_delay_or_error_on_a_payslip_or_payment %} 
Custom field to indicate whether there is an error related to payslip or payment
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__is_this_a_long_process %} 
Custom field to indicate whether the ticket is a long process
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__zd_app_ai_urgency_check %} 
Custom field to indicate whether the Support AI flagged a ticket as urgent
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__zd_app_ai_urgency_comment_posted %} 
Custom field to indicate whether the Support AI posted the urgency message in the ticket
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__zd_app_ai_urgency_detector_flow %} 
Custom field to indicate whether the tickets are being checked by the AI to detect the urgency
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__is_ae_leading_the_convo %} 
Indicates whether the Account Executive (AE) is already leading the conversation on a ticket that sits in the Scale Pooled group.  

This field comes from a checkbox in Zendesk called **“AE leading convo”**, added by the CXAA team for the Scale CSM team. Its purpose is to provide cleaner data for reporting by marking tickets where AEs are already engaged, so these tickets can be excluded from SLA and performance metrics.  

**Key points:**  
- Checking this box **does not stop SLA clocks**.  
- Tickets **cannot be rerouted** from Zendesk to Gainsight.  
- Primarily used for **accurate reporting and performance reviews**.  
- Ultimate solution is AE enablement; this checkbox is a temporary measure to reduce noise in reporting.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__manual_long_process_category %} 
Custom field to indicate the type of manual long process of the ticket
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__product_area %} 
Detailed product area linked to ticket; add_payment, deel_card, invoices, withdrawals
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__reason_for_incident_and_action %} 
Reason for the incident of the ticket and the action that followed
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__timezone %} 
Custom field indicating the timezone of the ticket
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__what_action_is_required_from_payroll %} 
Custom field to show what action is needed from payroll
1.clear_action_or_processing
2.doesn’t_require_action_or_information
3.knowledge_or_information
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__seconds_spent_on_last_ticket_update %} 
Number of seconds spent during the last ticket update session
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__total_seconds_spent_on_ticket %} 
Total number of seconds spent on this ticket
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__escalation_decline_reason %} 
This is filled on escalated tickets that have been declined. - NOT on the original ticket. Options are
incorrect_escalation
knowledge_gap
cannot_reproduce
panic_button_incorrect_use
incomplete/incorrect_information
duplicate_or_obsolete
rapid_support_false_positive
team_is_on_jira
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__od_article_efficiency %}
### Possible Values  
- `od_article_information_complete`  
- `od_article_information_incomplete/outdated`  
- `od_article_information_not_found_in_opendeel`  
- `od_article_l2_process___escalation_required`  

### Usage  
This field is used for **OKR Tracking** to ensure that **> 80% of KB Articles** are linked to Zendesk tickets.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__what_is_the_issue_about_techops %} 
Indicates the primary reason for a TechOps-related Zendesk support ticket submitted through the TechOps form. This field captures the specific issue reported by the user, which may relate to system errors, data synchronization problems, login difficulties, or feature clarity.  

Possible values:  
- **other_techops** – A general TechOps issue that does not fit into the predefined categories.  
- **an_error_that_was_too_difficult_for_the_client_to_understand** – A complex error that the client was unable to interpret.  
- **a_worker_that_was_unable_to_login__only_for_sso_** – An issue where a worker was unable to log in due to Single Sign-On (SSO) authentication.  
- **employee_profile_data_sync** – A problem related to syncing employee profile data.  
- **feature_lacks_how_to_use_clarity** – A feature that lacks sufficient clarity on how to use it.  
- **employee_timeoff_sync** – An issue with syncing employee time-off data.  
- **invoice_not_syncing** – A problem where an invoice fails to sync properly.  
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__explain_the_core_issue_reported_techops %} 
Field to provide an explanation about the techops issue reported to give more context to the ticket
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__outbound_inbound %} 
Custom field from Zendesk which tags the ticket as inbound or outbound.
Logic is inbound by default

If Ticket is opened in Zendesk UI by agent and doesnt include internal_form tag - outbound
If Ticket is EOR 2.0 or termination - outbound
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__escalation_macro_type %} 
Categorizes the type of escalation macros used in Zendesk tickets.
Represents predefined escalation flows triggered during support interactions.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__fintech_escalation_type %} 
Classifies escalations related to fintech issues in Zendesk tickets.
This field helps differentiate specific types of fintech-related escalations.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__success_scale_pooled_request_type %} 
Classifies Request Types only related to Success Scale Pooled tickets.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets__mobility_case_link %} 
Link to the mobility case in admin
{% enddocs %}
