 # zendesk_support_deel__tickets

{% docs zendesk_support_deel__tickets__agent_comments_list %}
List of all comments left on the ticket by an agent. This is primarily used for filtering in Looker.
{% enddocs %}

{% docs zendesk_support_deel__tickets__requester_comments_list %}
List of all public comments left on the ticket by an end user. This is primarily used for filtering in Looker.
{% enddocs %}

{% docs zendesk_support_deel__tickets__all_comments_list %}
List of all public comments left on the ticket by any user. This is primarily used for filtering in Looker.
{% enddocs %}

{% docs zendesk_support_deel__tickets__number_of_agent_public_comments %}
The total number of public comments left on the ticket by an agent. This metric includes only the publicly visible comments made by agents handling the ticket.
{% enddocs %}

{% docs zendesk_support_deel__tickets__number_of_requester_public_comments %}
The total number of public comments left on the ticket by the requester. This metric counts only the publicly visible comments made by the individual who is indicated as requester of the ticket.
{% enddocs %}

{% docs zendesk_support_deel__tickets__number_of_hrx_public_comments %}
The total number of public comments left on the ticket by the HRX team. This metric counts a comment as an HRX public comment only when the comment body contains specific keywords such as 'employee' or 'experience' and is publicly visible.
{% enddocs %}

{% docs zendesk_support_deel__tickets__proactive_call_incident_at %}
Timestamp of the first proactive call incident on the ticket. This is indicated by the following tags being added: (call_suggested_7days,call_suggested_ai_sentiment,call_suggested_onboarding,call_suggested_multiple_reopens,call_suggested_multiple_reassignments,call_suggested_callme)
{% enddocs %}

{% docs zendesk_support_deel__tickets__fintech_frt_user_id %}
Unique ID of the ZD user in the Fintech group that first left a comment on the ticket
{% enddocs %}

{% docs zendesk_support_deel__tickets__first_assignee_id %}
Unique ID of the ZD user first assigned to the ticket
{% enddocs %}

{% docs zendesk_support_deel__tickets__requester_previous_ticket_id %}
Unique ID of the ticket that was previously submitted by this ticket's requester
{% enddocs %}

{% docs zendesk_support_deel__tickets__agent_assigned_atm_incident_raised %}
Name of the ZD user that was assigned to the ticket at the time that the incident was raised
{% enddocs %}

{% docs zendesk_support_deel__tickets__agent_filling_ticket_name %}
Name of the ZD user who left feedback
{% enddocs %}

{% docs zendesk_support_deel__tickets__agent_filling_ticket_pod %}
Pod of the ZD user who left feedback
{% enddocs %}

{% docs zendesk_support_deel__tickets__agent_filling_ticket_team %}
Team of the ZD user who left feedback
{% enddocs %}

{% docs zendesk_support_deel__tickets__agent_work_time_sla_name %}
Display name of the SLA metric for 'agent_work_time'
{% enddocs %}

{% docs zendesk_support_deel__tickets__avg_min_first_reply_time %}
Average first reply time in business minutes
{% enddocs %}

{% docs zendesk_support_deel__tickets__avg_min_next_reply_time %}
Average next reply time in business minutes
{% enddocs %}

{% docs zendesk_support_deel__tickets__count_agent_work_time %}
Number of times the 'agent_work_time' SLA is applied to the ticket
{% enddocs %}

{% docs zendesk_support_deel__tickets__domain_product_team_mapping %}
Domain product team
{% enddocs %}

{% docs zendesk_support_deel__tickets__enduser_abandoned_after_5m_frt %}
Indicates if the end user abandoned the chat after 5 min
{% enddocs %}

{% docs zendesk_support_deel__tickets__escalated_side_ticket_priority %}
Priority of the escalated side ticket
{% enddocs %}

{% docs zendesk_support_deel__tickets__escalated_side_ticket_status %}
Status of the escalated side ticket
{% enddocs %}

{% docs zendesk_support_deel__tickets__escalated_ticket_assignee %}
Name of the assignee on the escalated side ticket
{% enddocs %}

{% docs zendesk_support_deel__tickets__escalated_ticket_handoffed_to %}
Handoff destination of escalated ticket
{% enddocs %}

{% docs zendesk_support_deel__tickets__escalator_age %}
Age of the ZD user who escalated the ticket
{% enddocs %}

{% docs zendesk_support_deel__tickets__escalator_cohort %}
Cohort of the ZD user who escalated the ticket 
{% enddocs %}

{% docs zendesk_support_deel__tickets__escalator_cohort_flag %}
Cohort flag of the ZD user who escalated the ticket
{% enddocs %}

{% docs zendesk_support_deel__tickets__escalator_cohort_starting_flag %}
Cohort starting flag of the ZD user who escalated the ticket
{% enddocs %}

{% docs zendesk_support_deel__tickets__escalator_name %}
Name of the ZD user who escalated the ticket
{% enddocs %}

{% docs zendesk_support_deel__tickets__escalator_pod %}
Pod of the ZD user who escalated the ticket
{% enddocs %}

{% docs zendesk_support_deel__tickets__escalator_team_lead %}
Team lead of the ZD user who escalated the ticket
{% enddocs %}

{% docs zendesk_support_deel__tickets__fintech_frt_user_name %}
Name of the ZD user in theh Fintech group that first left a comment on the ticket
{% enddocs %}

{% docs zendesk_support_deel__tickets__first_assignee_age %}
Age of the ZD user first assigned to the ticket
{% enddocs %}

{% docs zendesk_support_deel__tickets__first_assignee_cohort %}
Cohort of the ZD user first assigned to the ticket
{% enddocs %}

{% docs zendesk_support_deel__tickets__first_assignee_cohort_starting_flag %}
Starting flag of the ZD user first assigned to the ticket
{% enddocs %}

{% docs zendesk_support_deel__tickets__first_assignee_name %}
Name of the ZD user first assigned to the ticket
{% enddocs %}

{% docs zendesk_support_deel__tickets__first_assignee_pod_affiliation %}
Pod of the ZD user first assigned to the ticket
{% enddocs %}

{% docs zendesk_support_deel__tickets__first_assignee_support_team_lead %}
Support team lead of the ZD user first assigned to the ticket
{% enddocs %}

{% docs zendesk_support_deel__tickets__first_reply_time_sla_name %}
Name of the SLA for the first reply time.
{% enddocs %}

{% docs zendesk_support_deel__tickets__handoff_destination %}
Destination to which the ticket was handed off.
{% enddocs %}

{% docs zendesk_support_deel__tickets__has_proactive_call_incident %}
Indicates whether there was a proactive call incident.
{% enddocs %}

{% docs zendesk_support_deel__tickets__hold_status_duration_hours %}
Duration in hours for which the ticket was on hold.
{% enddocs %}

{% docs zendesk_support_deel__tickets__inbound_or_outbound %}

Indicates whether the ticket is inbound or outbound based on the role of the ticket submitter and the recipient email. 

- If the submitter's role is either 'agent' or 'admin', the ticket is considered outbound if the recipient email is not null; otherwise, it is considered inbound. 
- The logic evaluates as follows:
  - `is_submitter_agent`: True if the submitter's role is 'agent'.
  - `is_submitter_admin`: True if the submitter's role is 'admin'.
  - `inbound_or_outbound`: 'outbound' if the submitter is either an agent or admin and the recipient email is not null; otherwise, 'inbound'.
{% enddocs %}

{% docs zendesk_support_deel__tickets__internal_help_requester_cohort %}
For internal help tickets, cohort of the ZD user who submitted the ticket.
{% enddocs %}

{% docs zendesk_support_deel__tickets__internal_help_requester_cohort_flag %}
For internal help tickets, cohort flag of the ZD user who submitted the ticket.
{% enddocs %}

{% docs zendesk_support_deel__tickets__internal_help_requester_cohort_starting_flag %}
For internal help tickets, cohort starting flag of the ZD user who submitted the ticket.
{% enddocs %}

{% docs zendesk_support_deel__tickets__internal_help_requester_pod %}
For internal help tickets, pod of the ZD user who submitted the ticket.
{% enddocs %}

{% docs zendesk_support_deel__tickets__internal_help_requester_team_lead %}
For internal help tickets, team lead of the ZD user who submitted the ticket.
{% enddocs %}

{% docs zendesk_support_deel__tickets__is_allow_channelback %}
Indicates whether channelback is allowed for the ticket.
{% enddocs %}

{% docs zendesk_support_deel__tickets__is_call_successful %}
Indicates whether the call associated with the ticket was successful.
{% enddocs %}

{% docs zendesk_support_deel__tickets__is_deel_advance_approved %}
Indicates whether the Deel advance has been approved.
{% enddocs %}

{% docs zendesk_support_deel__tickets__is_delayed_handoff %}
Indicates whether there was a delayed handoff.
{% enddocs %}

{% docs zendesk_support_deel__tickets__is_eor_quote_approved %}
Indicates whether the EOR quote was approved.
{% enddocs %}

{% docs zendesk_support_deel__tickets__is_escalated_to_jira_eng_l3 %}
Indicates whether the ticket was escalated to JIRA Engineering Level 3 (Jira escalated tag applied)
{% enddocs %}

{% docs zendesk_support_deel__tickets__is_internal_help_ticket %}
Indicates whether the ticket is a internal help ticket (ie. was triggered by a 'Support Internal requests')
{% enddocs %}

{% docs zendesk_support_deel__tickets__is_poa_approved %}
Indicates whether the POA has been approved.
{% enddocs %}

{% docs zendesk_support_deel__tickets__is_submitted_during_employee_onboarding %}
Indicates whether the ticket was submitted during employee onboarding.
{% enddocs %}

{% docs zendesk_support_deel__tickets__is_submitter_agent %}
Indicates whether the submitter of the ticket is an agent.
{% enddocs %}

{% docs zendesk_support_deel__tickets__jira_escalated_team_owner %}
Owner of the team to which the ticket was escalated in JIRA.
{% enddocs %}

{% docs zendesk_support_deel__tickets__last_chat_load_root_cause %}
Root cause identified in the last chat load.
{% enddocs %}

{% docs zendesk_support_deel__tickets__next_reply_time_sla_name %}
Name of the SLA for the next reply time.
{% enddocs %}

{% docs zendesk_support_deel__tickets__number_of_public_comments %}
The total number of public comments in the ticket, including those made by agents, requesters, and submitters. This metric accounts for all publicly visible interactions within a ticket.
{% enddocs %}

{% docs zendesk_support_deel__tickets__number_of_end_user_comments %}
Total number of comments made by the end user on the ticket.
{% enddocs %}

{% docs zendesk_support_deel__tickets__number_of_ex_comments %}
Total number of Employee Experience public comments on the ticket.
{% enddocs %}

{% docs zendesk_support_deel__tickets__original_ticket_was_incorrectly_escalated %}
Indicates whether the original ticket was incorrectly escalated.
{% enddocs %}

{% docs zendesk_support_deel__tickets__periodic_update_time_sla_name %}
Name of the SLA for periodic update time.
{% enddocs %}

{% docs zendesk_support_deel__tickets__pod_agent_assigned_atm_incident_raised %}
Indicates of the ZD user assigned when the incident was raised.
{% enddocs %}

{% docs zendesk_support_deel__tickets__program_mapping %}
Mapping of the program associated with the ticket.
{% enddocs %}

{% docs zendesk_support_deel__tickets__requester_previous_ticket_has_autoclosed_tag %}
Indicates whether the requester's previous ticket has an auto-closed tag.
{% enddocs %}

{% docs zendesk_support_deel__tickets__requester_previous_ticket_recipient_email %}
Email address of the recipient of the requester's previous ticket.
{% enddocs %}

{% docs zendesk_support_deel__tickets__requester_wait_time_sla_name %}
Name of the SLA for requester wait time.
{% enddocs %}

{% docs zendesk_support_deel__tickets__root_cause_team %}
Team responsible for identifying the root cause.
{% enddocs %}

{% docs zendesk_support_deel__tickets__submitter_category %}
Category of the ticket submitter; internal or customer
{% enddocs %}

{% docs zendesk_support_deel__tickets__submitter_email %}
Email address of the ZD user who submitted the ticket
{% enddocs %}

{% docs zendesk_support_deel__tickets__submitter_name %}
Name of the ZD user who submitted the ticket
{% enddocs %}

{% docs zendesk_support_deel__tickets__submitter_pod %}
Pod of the ZD user who submitted the ticket
{% enddocs %}

{% docs zendesk_support_deel__tickets__submitter_role %}
Role of the ZD user who submitted the ticket
{% enddocs %}

{% docs zendesk_support_deel__tickets__submitter_team_lead %}
Team lead of the ZD user who submitted the ticket
{% enddocs %}

{% docs zendesk_support_deel__tickets__tagged_pod %}
Pod tagged in the ticket.
{% enddocs %}

{% docs zendesk_support_deel__tickets__team_assigned_atm_incident_raised %}
Team of the ZD user assigned with the incident was raised
{% enddocs %}

{% docs zendesk_support_deel__tickets__ticket_absorbed_by %}
Team absorbing the ticket (L1 or L2)
{% enddocs %}

{% docs zendesk_support_deel__tickets__ticket_escalated_from_priority %}
Priority of the ticket that this one was escalated from
{% enddocs %}

{% docs zendesk_support_deel__tickets__times_reopened %}
Number of times the ticket has been reopened (based on CX volume)
{% enddocs %}

{% docs zendesk_support_deel__tickets__total_minutes_agent_work_time %}
Total business minutes spent on 'agent_working_time' SLA
{% enddocs %}

{% docs zendesk_support_deel__tickets__total_minutes_periodic_update_time %}
Total business minutes spent on 'periodic_update_time' SLA
{% enddocs %}

{% docs zendesk_support_deel__tickets__total_minutes_requester_wait_time %}
Total business minutes spent on 'requester_wait_time' SLA
{% enddocs %}

{% docs zendesk_support_deel__tickets__was_incorrectly_escalated %}
Indicates whether the ticket was incorrectly escalated.
{% enddocs %}

{% docs zendesk_support_deel__tickets__was_internal_help_requested_on_this_ticket %}
Indicates whether internal help was requested on this ticket (ie. this ticket triggered someone to create another ticket using the Support form)
{% enddocs %}

{% docs zendesk_support_deel__tickets__type_of_internal_help_requested_on_this_ticket %}
The type of internal help that was last requested on this ticket (ie. the help that this ticket triggered someone to need)
One of:
1. assistance_request
2. transfer_approval
3. phone_support
4. reassignment_request
5. takeover
6. escalation
7. fast_lane
{% enddocs %}

{% docs zendesk_support_deel__tickets__internal_help_assistance_requests_on_this_ticket %}
The number of internal help assistance requests submitted from this ticket. 
This is calculated by looking at the number of tickets with support_internal_request_type as 'assistance_request', that also have this ticket as the 'internal request original ticket'
{% enddocs %}

{% docs zendesk_support_deel__tickets__internal_help_transfer_approvals_on_this_ticket %}
The number of internal help assistance requests submitted from this ticket. 
This is calculated by looking at the number of tickets with support_internal_request_type as 'transfer_approval', that also have this ticket as the 'internal request original ticket'
{% enddocs %}

{% docs zendesk_support_deel__tickets__internal_help_escalations_on_this_ticket %}
The number of internal help assistance requests submitted from this ticket. 
This is calculated by looking at the number of tickets with support_internal_request_type as 'escalation', that also have this ticket as the 'internal request original ticket'
{% enddocs %}

{% docs zendesk_support_deel__tickets__zd_on_hold_with_jira_escalated_already_closed %}
Indicates whether the ticket is on hold with JIRA escalation already closed.
{% enddocs %}

{% docs zendesk_support_deel__tickets__fintech_frt_at %}
Timestamp of the first comment left by a Fintech group user
{% enddocs %}

{% docs zendesk_support_deel__tickets__first_comment_after_breach_at %}
Timestamp of the first comment after a requester wait time breach.
{% enddocs %}

{% docs zendesk_support_deel__tickets__first_comment_created_at %}
Timestamp of when the first comment was created.
{% enddocs %}

{% docs zendesk_support_deel__tickets__first_agent_comment_created_at %}
Timestamp of when the first comment was created by an agent (both internal or public).
{% enddocs %}

{% docs zendesk_support_deel__tickets__first_requester_comment_created_at %}
Timestamp of when the first comment was created by the requester (both internal or public).
{% enddocs %}

{% docs zendesk_support_deel__tickets__first_public_comment_created_at %}
Timestamp of when the first public comment was created.
{% enddocs %}

{% docs zendesk_support_deel__tickets__first_agent_public_comment_created_at %}
Timestamp of when the first public comment was created by an agent.
{% enddocs %}

{% docs zendesk_support_deel__tickets__first_requester_public_comment_created_at %}
Timestamp of when the first public comment was created by the requester.
{% enddocs %}

{% docs zendesk_support_deel__tickets__last_comment_created_at %}
Timestamp of when the last comment was created (both internal or public).
{% enddocs %}

{% docs zendesk_support_deel__tickets__last_public_comment_created_at %}
Timestamp for Last Public Comment in the ticket 
{% enddocs %}

{% docs zendesk_support_deel__tickets__last_agent_comment_created_at %}
Timestamp for the last comment made by an agent on the ticket, whether internal or public. This metric captures the creation time of the most recent agent comment in the ticket.
{% enddocs %}

{% docs zendesk_support_deel__tickets__last_agent_public_comment_created_at %}
Timestamp for Agent Last Public Comment
{% enddocs %}

{% docs zendesk_support_deel__tickets__last_requester_comment_created_at %}
Timestamp for the last comment made by the requester on the ticket, whether internal or public. This metric captures the creation time of the most recent comment from the ticket requester.
{% enddocs %}

{% docs zendesk_support_deel__tickets__last_requester_public_comment_created_at %}
Timestamp for Requester Last Public Comment
{% enddocs %}

{% docs zendesk_support_deel__tickets__first_status_update_after_breach_at %}
Timestamp of the first status update after a requester wait time breach.
{% enddocs %}

{% docs zendesk_support_deel__tickets__last_cx_public_comment_created_at %}
Timestamp of the last public comment created by a customer support agent on the ticket. A customer support agent is defined as one belonging to a group mapped under either 'Support L1' or 'Support L2' group categories in Zendesk.
{% enddocs %}

{% docs zendesk_support_deel__tickets__last_hrx_public_comment_created_at %}
Timestamp of the last public comment created by an HRX agent on the ticket. A HRX agent is defined as one belonging to a group mapped under either 'HR Experience' group categories in Zendesk.
{% enddocs %}

{% docs zendesk_support_deel__tickets__last_payroll_public_comment_created_at %}
Timestamp of the last public comment created by a Payroll agent on the ticket. A Payroll agent is defined as one belonging to a group mapped under either 'Payroll' group categories in Zendesk.
{% enddocs %}

{% docs zendesk_support_deel__tickets__last_root_cause_date %}
Date of the last identified root cause.
{% enddocs %}

{% docs zendesk_support_deel__tickets__requester_previous_ticket_created_at %}
Timestamp of the requester's previous ticket creation.
{% enddocs %}

{% docs zendesk_support_deel__tickets__tag_l1_escalated_to_l2_support_at %}
Timestamp when the ticket was escalated from L1 to L2 support (based on tag)
{% enddocs %}

{% docs zendesk_support_deel__tickets__ticket_escalated_from_created_at %}
Creation timestamp of the ticket that this one was escalated from
{% enddocs %}

{% docs zendesk_support_deel__tickets__is_variance_reason_unclear %}
True if ticket is tagged as 'variance_used' and not tagged 'variance_reason_unclear', null if not tagged 'variance_used'
{% enddocs %}

{% docs zendesk_support_deel__tickets__was_agent_work_time_sla_breached %}
Has agent_work_time SLA breached at least once on this ticket
{% enddocs %}

{% docs zendesk_support_deel__tickets__was_requester_wait_time_sla_breached %}
Has requester_wait_time SLA breached at least once on this ticket
{% enddocs %}

{% docs zendesk_support_deel__tickets__was_first_reply_time_sla_breached %}
Has first_reply_time SLA breached at least once on this ticket
{% enddocs %}

{% docs zendesk_support_deel__tickets__was_next_reply_time_sla_breached %}
Has next_reply_time SLA breached at least once on this ticket
{% enddocs %}

{% docs zendesk_support_deel__tickets__was_resolution_time_sla_breached %}
Has resolution_time SLA breached at least once on this ticket
{% enddocs %}

{% docs zendesk_support_deel__tickets__was_periodic_update_time_sla_breached %}
Has periodic_update_time SLA breached at least once on this ticket
{% enddocs %}

{% docs zendesk_support_deel__tickets__first_calcom_booking_started_at %}
Timestamp of the first calcom booking (not cancelled or rejected) start that is linked to the ticket
{% enddocs %}

{% docs zendesk_support_deel__tickets__last_calcom_booking_started_at %}
Timestamp of the first calcom booking (not cancelled or rejected) start that is linked to the ticket
{% enddocs %}

{% docs zendesk_support_deel__tickets__direct_escalations %}
The number of direct escalations triggered from this ticket. This includes Zendesk and Jira. This can be more than 1 if there were incorrect escalations, or if further teams needed to be involved.
{% enddocs %}

{% docs zendesk_support_deel__tickets__direct_zd_escalations %}
The number of direct Zendesk escalations triggered from this ticket. This includes Zendesk and Jira. This can be more than 1 if there were incorrect escalations, or if further teams needed to be involved.
{% enddocs %}

{% docs zendesk_support_deel__tickets__direct_jira_escalations %}
The number of direct Jira escalations triggered from this ticket. This includes Zendesk and Jira. This can be more than 1 if there were incorrect escalations, or if further teams needed to be involved.
{% enddocs %}

{% docs zendesk_support_deel__tickets__direct_deescalations %}
The number of direct DEescalations triggered from this ticket. This should just be one.
{% enddocs %}

{% docs zendesk_support_deel__tickets__is_root_ticket %}
Boolean to indicate if this ticket is the root of the movement chain. This means it was the start of this support case.
{% enddocs %}

{% docs zendesk_support_deel__tickets__is_this_an_escalated_ticket_from_l1 %}
Boolean to indicate if this is an escalated ticket that started in L1.
{% enddocs %}

{% docs zendesk_support_deel__tickets__is_this_an_escalated_ticket %}
Boolean to indicate if this is an escalated ticket
{% enddocs %}

{% docs zendesk_support_deel__tickets__last_escalated_to_group %}
The group that this ticket is last escalated to. ie if there were multiple escalations, this field shows the destination group of the last escalation.
{% enddocs %}

{% docs zendesk_support_deel__tickets__last_escalated_to_level %}
The level that this ticket is last escalated to. ie if there were multiple escalations, this field shows the destination level of the last escalation.
{% enddocs %}

{% docs zendesk_support_deel__tickets__is_incorrectly_escalated_ticket %}
Boolean to indicate if this ticket is an incorrectly escalated ticket. This usually means that this ticket has been closed and returned to the original.
{% enddocs %}

{% docs zendesk_support_deel__tickets__is_l1_customer_support_ticket %}
Boolean to indicate if this ticket is considered a customer support ticket.
It takes into account several filters; 
tagged 'support_ticket', 
does not have a spam root cause, 
the requester is not within Customer Support in Deel, 
is not auto closed
is not 'Support Internal requests'
{% enddocs %}

{% docs zendesk_support_deel__tickets__absorbed_by_level %}
This indicates the level that absorbed the ticket. This is only relevant for tickets that have is_l1_customer_support_ticket = true.
If the ticket is not escalated, this is L1, otherwise, this is the last_escalated_to_level
{% enddocs %}

{% docs zendesk_support_deel__tickets__absorbed_by_group %}
This indicates the group that absorbed the ticket. This is only relevant for tickets that have is_l1_customer_support_ticket = true.
If the ticket is not escalated, this is L1, otherwise, this is the last_escalated_to_group
{% enddocs %}

{% docs zendesk_support_deel__tickets__escalated_from_group %}
Group that this ticket was escalated from
{% enddocs %}

{% docs zendesk_support_deel__tickets__escalated_from_level %}
Level that this ticket was escalated from
{% enddocs %}

{% docs zendesk_support_deel__tickets__assignments %}
Number of assignments on the ticket, including the first one. Agents can be assigned multiple times so this can be higher than the number of assigned agents.
{% enddocs %}

{% docs zendesk_support_deel__tickets__distinct_assignees %}
Number of distinct assignees who have been assigned to the ticket.
{% enddocs %}

{% docs zendesk_support_deel__tickets__handlings %}
Number of handlings that have taken place on the ticket. A handling takes into account status and assignee changes
{% enddocs %}

{% docs zendesk_support_deel__tickets__escalated_to_group_list %}
List of distinct groups that this ticket is escalated to.
{% enddocs %}

{% docs zendesk_support_deel__tickets__deel_organization_id %}
Unique Deel ID of the org linked to the ticket. formed using the organization of the requester, or linked to the ticket.
{% enddocs %}
