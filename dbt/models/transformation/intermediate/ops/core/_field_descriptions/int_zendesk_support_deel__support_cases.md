# int_zendesk_support_deel__support_cases

{% docs int_zendesk_support_deel__support_cases__last_movement_linked_id %}
Unique ID of the last ticket/issue in the chain.
This can be a ZD ID or a jira issue key
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__channel_list %}
List of unique channels that the attributed to the tickets in the support case chain.
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__csat_total_score %}
Total score of all CSATS submitted for tickets in the support case chain
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__csats_submitted %}
Total number of CSATS submitted for tickets in the support case chain
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__root_cause_support %}
Root cause of the root ticket
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__distinct_agents %}
Number of distinct agents assigned to the support case, across all tickets
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__distinct_agents_root_ticket %}
Number of distinct agents assigned to the root ticket of the support case
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__distinct_agents_escalated_tickets %}
Number of distinct agents assigned to all escalated tickets from the support case (excluding the root ticket)
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__distinct_issues_involved %}
Number of distinct Jira issues linked to the support case
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__distinct_tickets_involved %}
Number of distinct ZD tickets linked to the support case
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__distinct_wb_tasks_involved %}
Number of distinct WB tasks linked to the support case
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__distinct_gainsight_ctas_involved %}
Number of distinct Gainsight CTAs linked to the support case
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__distinct_components_involved %}
Number of distinct tickets/issues/tasks/CTAs linked to the support case.
The most simple cases just start in ZD and are resolved within one ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__escalations %}
Number of escalations within the support case (can be to ZD or Jira)
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__transfers %}
Number of transfers within the support case
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__follow_ups %}
Number of follow ups within the support case
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__ih_requests %}
Number of Internal help requests submitted on this support case
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__follow_ups_by_end_user %}
Number of follow ups initiated by the end user within the support case
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__frt_business_seconds %}
First reply time of the support case in business seconds (excluding weekends).
This is the embedded ZD calc of the FRT on the root ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__reopenings_by_end_user %}
Number of times that tickets linked to this support case are reopened by the end user according to 'CX volume' logic
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__openings_from_hold %}
Number of times that tickets linked to this support case are opened from hold according to 'CX volume' logic
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__frt_calendar_seconds %}
First reply time of the support case in calendar seconds (excluding weekends).
This is the embedded ZD calc of the FRT on the root ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__pending_calendar_seconds %}
Total time in calendar seconds that tickets linked to this root ticket spend in 'pending' status. Includes weekends
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__pending_business_seconds %}
Total time in business seconds that tickets linked to this root ticket spend in 'pending' status. Excludes weekends
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__groups_list %}
List of the groups that the support case is escalated to in chronological order
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__issue_keys %}
Array of the issue keys that the support case passes through
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__last_group_category %}
The group category associated with the last linked ticket in a support case.

For Zendesk tickets: This is the group category mapped to the last group in Zendesk in our internal spreadsheet.
For Jira tickets: This is the mapped group category linked to the fields 'Team Owning the Request' or 'SOP Team' fields in internal spreadsheets as long as the Issue belongs to projects OSHD, COHD, or Engineer Escalations.
If it does not belong to any of these projects, it will be assigned an 'Other JIRA Project' value.
If the issue was deleted or its not synced in our Warehouse will be assigned the value 'N/A'
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__last_movement_to_group %}
Last escalation on the support case
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__last_movement_to_tool %}
Tool that the support case ends in
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__movements %}
Number of ticket/issue movements in the support case
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__negative_csats_submitted %}
Number of negative CSATs submitted across the support case
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__profile_type %}
Profile type of the requester on the first ticket on the support case
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__processing_time_business_seconds %}
Total number of seconds spent on TPT across all metrics linked to the support case, excluding weekends
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__processing_time_calendar_seconds %}
Total number of seconds spent on TPT across all metrics linked to the support case
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__via_channel %}
The channel of the root ticket
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__via_channel_category %}
The channel category of the root ticket
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__was_started_in_ai %}
Boolean to indicate if the support case was initiated with Deel AI (not just inbox) and escalated
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__created_at %}
Timestamp when the support case was created (Deel AI chat created or first ticket)
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__solved_at %}
Timestamp when the support case was solved.
Solved timestamp of the last ticket movement on the support case
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__escalated_to_zd_at %}
Timestamp when the support case was escalated from AI to an agent.
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__is_outbound %}
True if the root ticket of the support case is outbound
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__aisat_total_score %}
Total score of all AISATs submitted for tickets in the support case chain
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__aisats_submitted %}
Total number of AISATs submitted for tickets in the support case chain
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__negative_aisats_submitted %}
Total number of AISATs submitted for tickets in the support case chain that were less than 3
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__agent_aisat_total_score %}
Total score of all agent AISATs submitted for tickets in the support case chain. Agent AISATs assess the zendesk ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__agent_aisats_submitted %}
Total number of agent AISATs submitted for tickets in the support case chain. Agent AISATs assess the zendesk ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__negative_agent_aisats_submitted %}
Total number of agent AISATs submitted for tickets in the support case chain that were less than 3. Agent AISATs assess the zendesk ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__ai_aisat_total_score %}
Total score of all AI AISATs submitted for tickets in the support case chain. AI AISATs assess the Deel AI conversation.
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__ai_aisats_submitted %}
Total number of AI AISATs submitted for tickets in the support case chain. AI AISATs assess the Deel AI conversation.
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__negative_ai_aisats_submitted %}
Total number of AI AISATs submitted for tickets in the support case chain that were less than 3. AI AISATs assess the Deel AI conversation.
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__agent_support_started_at %}
Timestamp for when the agent support started. For cases that began in AI, this is the timestamp it was escalated to an agent.
Otherwise its when the case was created (root ticket was created)
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__ai_support_started_at %}
Timestamp for when the AI support started. For cases that began in AI, this is the timestamp it was created.
Otherwise its null.
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__ai_support_closed_at %}
Timestamp for when the AI support stopped. For cases that are closed by AI, this is the closed time.
If the support case is escalated to an agent, this is the escalation timestamp.
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__case_type %}
Categorisation of the support case. This is the Ops department that the support case ends with
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__open_zd_tickets %}
Number of ZD tickets in the support case that are not closed
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__open_jira_issues %}
Number of Jira issues in the support case that are not closed
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__open_wb_tasks %}
Number of WB tasks in the support case that are not closed
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__open_gs_ctas %}
Number of Gainsight CTAs in the support case that are not closed
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__is_linked_in_deel_inbox %}
Boolean to indicate if the support case started in deel inbox,  ie has a Deel conversation ID. This includes Deel AI and raise an issue
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__are_all_movements_solved %}
Boolean to indicate if all linked tickets, WB issues, Jira issues etc are solved
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__requester_profile_type_count %}
Count of distinct profile types linked to this requester. Some of these may be rejected.
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__requester_profile_type_source %}
deel_inbox or zendesk. This is the source of the logic for requester profile type. Ideally most should come through deel_inbox.
{% enddocs %}
