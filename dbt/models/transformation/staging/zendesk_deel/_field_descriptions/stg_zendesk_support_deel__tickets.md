
# stg_zendesk_support_deel__tickets.sql

{% docs zendesk_support_deel_tickets__ticket_id %} 
Primary key. Automatically assigned when the ticket is created
{% enddocs %}

{% docs zendesk_support_deel_tickets__allow_channelback %} 
Is false if channelback is disabled, true otherwise. Only applicable for channels framework ticket
{% enddocs %}

{% docs zendesk_support_deel_tickets__assignee_id %} 
The agent currently assigned to the ticket
{% enddocs %}

{% docs zendesk_support_deel_tickets__brand_id %} 
Enterprise only. The id of the brand this ticket is associated with
{% enddocs %}

{% docs zendesk_support_deel_tickets__created_at %} 
When this record was created
{% enddocs %}

{% docs zendesk_support_deel_tickets__description %} 
Read-only first comment on the ticket. When creating a ticket, use comment to set the description.
{% enddocs %}

{% docs zendesk_support_deel_tickets__due_at %} 
If this is a ticket of type "task" it has a due date. Due date format uses ISO 8601 format.
{% enddocs %}

{% docs zendesk_support_deel_tickets__external_id %} 
An id you can use to link Zendesk Support tickets to local records
{% enddocs %}
 
{% docs zendesk_support_deel_tickets__forum_topic_id %} 
The topic in the Zendesk Web portal this ticket originated from, if any. The Web portal is deprecated
{% enddocs %}

{% docs zendesk_support_deel_tickets__group_id %} 
The group this ticket is assigned to
{% enddocs %}

{% docs zendesk_support_deel_tickets__has_incidents %} 
Is true if a ticket is a problem type and has one or more incidents linked to it. Otherwise, the value is false.
{% enddocs %}

{% docs zendesk_support_deel_tickets__is_public %} 
Is true if any comments are public, false otherwise
{% enddocs %}

{% docs zendesk_support_deel_tickets__updated_at %} 
When this record last got updated
{% enddocs %}

{% docs zendesk_support_deel_tickets__organization_id %} 
The organization of the requester. You can only specify the ID of an organization associated with the requester.
{% enddocs %}

{% docs zendesk_support_deel_tickets__admin_org_id %} 
Customfield that gets from ADMIN the requesters' organization ID.
{% enddocs %}

{% docs zendesk_support_deel_tickets__priority %} 
The urgency with which the ticket should be addressed. Allowed values are "urgent", "high", "normal", or "low".
{% enddocs %}

{% docs zendesk_support_deel_tickets__problem_id %} 
For tickets of type "incident", the ID of the problem the incident is linked to
{% enddocs %}
          
{% docs zendesk_support_deel_tickets__recipient %} 
The original recipient e-mail address of the ticket. Notification emails for the ticket are sent from this address
{% enddocs %}
          
{% docs zendesk_support_deel_tickets__requester_id %} 
The user who requested this ticket
{% enddocs %}

{% docs zendesk_support_deel_tickets__status %} 
The state of the ticket. Allowed values are "new", "open", "pending", "hold", "solved", or "closed".
{% enddocs %}

{% docs zendesk_support_deel_tickets__subject %} 
The value of the subject field for this ticket
{% enddocs %}

{% docs zendesk_support_deel_tickets__submitter_id %} 
The user who submitted the ticket. The submitter always becomes the author of the first comment on the ticket
{% enddocs %}

{% docs zendesk_support_deel_tickets__ticket_form_id %} 
Enterprise only. The id of the ticket form to render for the ticket
{% enddocs %}

{% docs zendesk_support_deel_tickets__type %} 
The type of this ticket. Allowed values are "problem", "incident", "question", or "task".
{% enddocs %}

{% docs zendesk_support_deel_tickets__url %} 
The API url of this ticket
{% enddocs %}

{% docs zendesk_support_deel_tickets__via_channel %} 
Channel the enduser used to contact us:
1.api
2.chat
3.email
4.instagram_dm
5.mobile
6.native_messaging
7.sample_ticket
8.side_conversation
9.sms
10.sunshine_conversations_facebook_messenger
11.sunshine_conversations_twitter_dm
12.system
13.voice
14.web
15.whatsapp
{% enddocs %}

{% docs zendesk_support_deel_tickets__via_channel_category %} 
Channel the enduser used to contact us:
1.native_messaging: 'native_messaging', 'sunshine_conversations_api', 'chat'
2.email: 'email', 'api', 'web', 'system'
3.social_media: 'instagram_dm', 'sunshine_conversations_facebook_messenger', 'sunshine_conversations_twitter_dm', 'whatsapp'
4.voice: voice
5.mobile: 'sms', 'mobile'
6.internal: 'side_conversation', 'sample_ticket'
7.Other: not included in any previous category
{% enddocs %}

{% docs zendesk_support_deel_tickets__via_source_from_id %} 
Link to source
{% enddocs %}

{% docs zendesk_support_deel_tickets__via_source_from_title %} 
Source from detail - not currently used in our organization
{% enddocs %}

{% docs zendesk_support_deel_tickets__via_source_rel %} 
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

{% docs zendesk_support_deel_tickets__custom_root_cause_employee_experience_ %} 
Custom root cause tag for employee experience
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_root_cause_support %} 
Custom root cause tag for Customer Support
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_role %} 
Custom tag to identify users' profile from admin
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_jira_active_ %} 
If ticket is linked to a JIRA Issue is true. 
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_issue_type %} 
Detail about type of issue (question, task,  problem, n/a) 
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_manual_kyc_root_cause %} 
Shows the manually inserted kyc root cause 
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_country %} 
Shows the country linked to the requester
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_new_kyc_request_root_cause %} 
Shows the new kyc root cause
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_sunshine_user_id %} 
Unique identifier for Zendesk Sunshine user
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_sunshine_conversation_id %} 
Unique identifier for Zendesk Sunshine conversation
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_employee_country %} 
Shows the country linked to the employee raising the ticket. Field for HRX
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_support_internal_help_request_type %} 
Shows the internal help request type:
1.escalation
2.reassignment_request
3.takeover
4.fast_lane
5.assistance_request
{% enddocs %}

{% docs zendesk_support_deel_tickets__opening_team_identity %} 
Shows the team who opened the ticket:
1.finance
2.fincrime
3.onboarding
4.operations
5.other_team
6.product
7.sales
{% enddocs %}
          
{% docs zendesk_support_deel_tickets__custom_what_is_your_request_or_inquiry_related_to_ %} 
Shows the inquiry type
{% enddocs %}

{% docs zendesk_support_deel_tickets__what_is_the_target_pod %} 
Custom Field named 'What is the Target POD?'. Indicates agent requested to transfer the ticket to this POD
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_why_did_the_user_reach_out %} 
Shows the user reason to reach out:
1.client_preferred_to_connect_with_me
2.bad_experience_with_support
3.i_need_support
4.irregular_urgent_matter
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_ex_escalated_ticket %} 
Shows the ex escalated side ticket id
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_ticket_escalated_from %} 
Shows the previous ticket id that originated the escalation
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_fin_crime_escalated_ticket %} 
Shows the fincrime escalated side ticket id
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_payroll_escalated_ticket %} 
Shows the payroll escalated side ticket id
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_legal_escalated_ticket %} 
Shows the legal escalated side ticket id
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_mobility_escalated_ticket %} 
Shows the moblity escalated side ticket id
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_global_payroll_escalated_ticket %} 
Shows the global payroll escalated side ticket id
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_side_ticket_id %} 
Shows the escalated side ticket id
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_escalator_id %} 
Shows the user id of the agent who escalated the ticket
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_domain %} 
Shows the domain associated to the root cause
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_product_team %} 
Shows the Product team associated to the root cause & domain
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_internal_help_reason %} 
Shows the reason for asking internal help
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_agent_owning_csat_id %} 
Agent_id receiving the CSAT
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_agent_owning_csat %} 
Agent receiving the CSAT
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_csat_reason %} 
CSAT feedback
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_agent_resolution %} 
CSAT resolution feedback
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_other_feedback %} 
CSAT other feedback
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_agent_csat_followup %} 
CSAT followup feedback
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_agent_csat_score %} 
CSAT Score
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_deel_cs_csat_score %} 
CSAT internal score
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_agent_empathy_score %} 
CSAT empathy score
{% enddocs %}

{% docs zendesk_support_deel_tickets__csat_answer1 %} 
Captures the CSAT first answer related to the main driver for the score.
{% enddocs %}

{% docs zendesk_support_deel_tickets__csat_answer2 %} 
Captures the CSAT second answer related to the main driver for the score.
{% enddocs %}

{% docs zendesk_support_deel_tickets__csat_additional_feedback %} 
CSAT freetext additional feedback.
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_manager_involved %} 
HRX Form to flag if Manager was Involved
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_why_sla_missed_ %} 
Indicate reason why sla was missed
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_how_easy_difficult_was_this_to_handle_ %} 
Indicate agent input of ticket difficulty
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_agent_feedback %} 
Agents input on an internal process question
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_is_there_a_relevant_open_deel_article_ %} 
Agent input if there is any OpenDeel article related to the request 
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_is_the_relevant_information_available_in_open_deel %} 
Agent input if there is any OpenDeel article with the relevant information related to the request 
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_would_you_suggest_adding_it_in_open_deel %} 
Agent input if there is any OpenDeel article with the relevant information related to the request 
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_link_to_open_deel_article_used %} 
Link to OpenDeel article used
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_was_screen_sharing_used_ %} 
Agent input if screenshare was used with customer 
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_destination_country_ %} 
Destination country for mobility team
{% enddocs %}

{% docs zendesk_support_deel_tickets__ai_sentiment %} 
AI assigns a sentiment to the customer messages in the conversation
{% enddocs %}

{% docs zendesk_support_deel_tickets__ai_sentiment_reasoning %} 
AI assigns a reason for the sentiment it assigned to the customer messages in the conversation
{% enddocs %}

{% docs zendesk_support_deel_tickets__ai_summary %} 
AI summary of the overall ticket.
{% enddocs %}

{% docs zendesk_support_deel_tickets__reason_for_fast_lane %} 
Custom Reason to request Support Fast Lane help
{% enddocs %}

{% docs zendesk_support_deel_tickets__proactive_call_rejection_reason %} 
Custom Field to explain the reason for rejecting the proactive call
{% enddocs %}

{% docs zendesk_support_deel_tickets__proactive_call_rejection_reason_other %} 
Custom Field to explain the reason for rejecting the proactive call when choosing "Other"
{% enddocs %}

{% docs zendesk_support_deel_tickets__ai_sentiment_comment_count %} 
Number of customer Comments the AI analyzed to assign a Sentiment to the conversation. 
{% enddocs %}

{% docs zendesk_support_deel_tickets__vensure_issue_reporter_name_and_department %} 
Vensure Form Customfield to identify Reporter & Department
{% enddocs %}

{% docs zendesk_support_deel_tickets__vensure_escalation_topic %} 
Vensure Form Customfield to identify escalation topic
{% enddocs %}

{% docs zendesk_support_deel_tickets__vensure_issue_urgency %} 
Vensure Form Customfield to identify issue urgency
{% enddocs %}

{% docs zendesk_support_deel_tickets__credit_control_reason %} 
Custom field to identify the reason for credit control
{% enddocs %}
