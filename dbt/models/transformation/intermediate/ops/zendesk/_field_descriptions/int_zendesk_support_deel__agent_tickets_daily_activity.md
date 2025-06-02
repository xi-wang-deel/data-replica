 # int_zendesk_support_deel__agent_tickets_daily_activity

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__agent_user_id %}
Unique ID of the user that is actioning on a ticket eg. breached SLA, solved ticket etc.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__eod_assigned_agent_id %}
Unique ID of the agent that was assigned to the ticket at the end of the day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__eod_group_id %}
Unique ID of the group that was assigned to the ticket at the end of the day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__ticket_id %}
""
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__agent_day_key %}
Unique key on an agent x day granularity. Formed using 'date' and 'agent_user_id'.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__d_date %}
Date spine.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__d_day_number %}
Date spine day of month.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__days_since_created %}
Number of days since the ticket was created.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__days_since_first_escalated %}
Number of days since the ticket was first escalated.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__eod_assigned_agent_name %}
Name of the agent that was assigned to the ticket at the end of the day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__eod_group_category %}
Group category that was assigned to the ticket at the end of the day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__eod_group_name %}
Name of the group that was assigned to the ticket at the end of the day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__eod_status %}
Status of the ticket at the end of the day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__is_ticket_created %}
Boolean to indicate the date that the ticket was created.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__ticket_agent_day_key %}
Unique key on a ticket x agent x day granularity. Formed using 'date', 'agent_user_id' and 'ticket_id'.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__ticket_day_key %}
Unique key on a ticket x day granularity. Formed using 'date' and 'ticket_id'.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__times_solved_by_agent %}
Number of times the ticket was solved by the agent on each day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__times_assigned_to_agent %}
Number of times the ticket was assigned to the agent on each day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__times_handled_by_agent %}
Number of times the ticket was handled by the agent on each day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__productivity_actions_by_agent %}
Number of productivity actions carried out by the agent on this ticket on each day
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__was_finally_solved_by_agent %}
Boolean to indicate the date that the ticket was solved for the last time and by which agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__was_first_solved_by_agent %}
Boolean to indicate the date that the ticket was first solved and by which agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__public_comment_count_by_agent %}
Number of public comments made by the agent on this ticket on each day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__internal_comment_count_by_agent %}
Number of internal comments made by the agent on this ticket on each day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__is_first_escalated_by_agent %}
Boolean to indicate the date that the ticket was first escalated and by which agent (the assignee at the time of escalation)
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__escalations_to_zd_by_agent %}
Number of escalations from this ticket to another ZD ticket by this agent
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__escalations_to_jira_by_agent %}
Number of escalations from this ticket to Jira by this agent
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__incorrect_escalations_to_zd_by_agent %}
Number of escalations from this ticket to another ZD ticket by this agent that are declined and considered an incorrect escalation.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__incorrect_escalations_to_jira_by_agent %}
Number of escalations from this ticket to Jira by this agent that are declined and considered an incorrect escalation.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__was_first_escalated_by_agent %}
Boolean if this is the first time that this ticket was escalated, indicates the agent doing the escalating
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__ticket_times_reopened %}
Number of times this ticket was reopened on this day
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__ticket_times_reopened_by_end_user %}
Number of times this ticket was reopened by an end user on this day
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__agent_activity_types %}
List of the types of activity that this agent did on this ticket on this day
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__agent_qa_score %}
QA score that the agent received on this ticket
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__is_agent_assigned %}
Boolean if this agent is assigned to the ticket at the end of this day
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__is_qa_passed %}
Boolean to indicate if this agent had a passed QA on this ticket on this day
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__ticket_csat_score_for_agent %}
CSAT score that the agent received on this ticket
{% enddocs %}