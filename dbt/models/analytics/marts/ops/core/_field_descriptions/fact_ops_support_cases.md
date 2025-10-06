# fact_ops_support_cases

{% docs fact_ops_support_cases__support_case_id %}
Unique key of the model
{% enddocs %}

{% docs fact_ops_support_cases__support_case_closed_by %}
Who closed the ticket; AI or agent
{% enddocs %}

{% docs fact_ops_support_cases__support_case_initiated_with %}
Who was the case opened with; AI or agent
{% enddocs %}

{% docs fact_ops_support_cases__time_to_close_business_seconds %}
Seconds between created at and solved at, including weekends
{% enddocs %}

{% docs fact_ops_support_cases__time_to_close_calendar_seconds %}
Seconds between created at and solved at, excluding weekends
{% enddocs %}

{% docs fact_ops_support_cases__ai_ticket_issue_summary %}
A summary of the issues discussed in the ticket. For AI handled tickets, the source is deel_ai_conversation_summary.
For agent handled tickets, the source is zendesk_ticket_summary. Where a ticket has been handled 
by both AI and Agent, we include only the summary from the agent conversation. This is because is some instances
AI conversations are merely customers asking to speak to an agent, therefore they are not as descriptive.
{% enddocs %}

{% docs fact_ops_support_cases__ai_ticket__issue_itemised %}
A detailed breakdown of the issues discussed in the ticket. For AI handled tickets, the source is deel_ai_conversation_summary.
For agent handled tickets, the source is zendesk_ticket_summary. Where a ticket has been handled 
by both AI and Agent, we include only the summary from the agent conversation. This is because is some instances
AI conversations are merely customers asking to speak to an agent, therefore they are not as descriptive.
{% enddocs %}

{% docs fact_ops_support_cases__first_requester_public_comment %}
First comment made on the root ticket or AI conversation
{% enddocs %}

{% docs fact_ops_support_cases__length_first_requester_public_comment %}
Length in characters of the first comment made on the root ticket or AI conversation
{% enddocs %}

{% docs fact_ops_support_cases__requester_contact_number_rolling_30d %}
Support case number for the same requester in the previous rolling 30 days (including the last case)
{% enddocs %}
