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

{% docs int_zendesk_support_deel__support_cases__distinct_issues_involved %}
Number of distinct Jira issues linked to the support case
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__distinct_tickets_involved %}
Number of distinct ZD tickets linked to the support case
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__escalations %}
Number of escalations within the support case (can be to ZD or Jira)
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__frt_business_seconds %}
First reply time of the support case in business seconds (excluding weekends).
This is the embedded ZD calc of the FRT on the root ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__frt_calendar_seconds %}
First reply time of the support case in calendar seconds (excluding weekends).
This is the embedded ZD calc of the FRT on the root ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__frt_instances %}
Number of times the FRT metric is applied.
This is the embedded ZD calc of the FRT on the root ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__groups_list %}
List of the groups that the support case is escalated to in chronological order
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__issue_keys %}
Array of the issue keys that the support case passes through
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__last_group_category %}
Current group category on the last ticket of the support case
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

{% docs int_zendesk_support_deel__support_cases__tpt_instances %}
Number of times the TPT metric is applied across the support case.
This is the embedded ZD calc of the TPT on the root ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__tpt_total_business_seconds %}
Total number of seconds spent on TPT across all metrics linked to the support case, excluding weekends
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__tpt_total_calendar_seconds %}
Total number of seconds spent on TPT across all metrics linked to the support case
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__trt_instances %}
Number of times the TRT metric is applied across the support case.
This is the embedded ZD calc of the TPT on the root ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__trt_total_business_seconds %}
Total number of seconds spent on TRT across all metrics linked to the support case, excluding weekends
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__trt_total_calendar_seconds %}
Total number of seconds spent on TRT across all metrics linked to the support case
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__via_channel %}
The channel of the root ticket
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__was_started_in_ai %}
Boolean to indicate if the support case was initiated with Deel AI and escalated
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__created_at %}
Timestamp when the support case was created (Deel AI chat created or first ticket)
{% enddocs %}

{% docs int_zendesk_support_deel__support_cases__solved_at %}
Timestamp when the support case was solved.
Solved timestamp of the last ticket movement on the support case
{% enddocs %}

