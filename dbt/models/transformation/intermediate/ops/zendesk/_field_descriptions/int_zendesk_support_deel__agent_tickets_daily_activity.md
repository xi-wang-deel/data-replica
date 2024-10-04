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

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__days_since_first_tagged_no_activity_for_3_days %}
Number of days since the ticket was first tagged as no activity for 3 days.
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

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__first_reply_breach_count_by_agent %}
Number of FRT breached by the agent on the ticket on each day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__is_ticket_created %}
Boolean to indicate the date that the ticket was created.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__next_reply_breach_count_by_agent %}
Number of NRT breached by the agent on the ticket on each day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__requester_wait_time_breach_count_by_agent %}
Number of Requester Wait Time breached by the agent on the ticket on each day (should never be more than 1)
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__resolution_time_breach_count_by_agent %}
Number of Resolution Time breached by the agent on the ticket on each day (should never be more than 1)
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

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__was_finally_solved_by_agent %}
Boolean to indicate the date that the ticket was solved for the last time and by which agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__was_first_solved_by_agent %}
Boolean to indicate the date that the ticket was first solved and by which agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__public_comment_count_by_agent %}
Number of public comments made by the agent on each day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__internal_comment_count_by_agent %}
Number of internal comments made by the agent on each day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__is_first_escalated_by_agent %}
Boolean to indicate the date that the ticket was first escalated and by which agent (the assignee at the time of escalation)
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__days_since_frt_first_breached_and_still_unreplied %}
Number of days since FRT breach has been flagged on this ticket. This is 1 on the day that the FRT is breached, then increases by 1 each day until the breach is fulfilled (ie. an agent replies to the customer).
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__days_since_nrt_first_breached_and_still_unreplied %}
Number of days since NRT breach has been flagged on this ticket. This is 1 on the day that the NRT is breached, then increases by 1 each day until the breach is fulfilled (ie. an agent replies to the customer).
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__days_since_first_unreplied_in_3_days %}
Number of days that the ticket has been flagged as unreplied for 3 days. This is 1 on the first day that the ticket is unreplied for 3 days then increases by 1 each day until the breach is fulfilled (ie. an agent replies to the customer).
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__days_since_first_unsolved_in_5_days %}
Number of days that the ticket has been flagged as unresolved for 5 days. This is 1 if on 5 days since created, the ticket is still unsolved, then increases by 1 each day until the breach is fulfilled (ie. the ticket is solved). 
If the ticket is then reopened, the count will continue as though it hadn't stopped. ie. it might flag 1,2,3,4 then null for 3 days then flag 8,9,10.
{% enddocs %}
