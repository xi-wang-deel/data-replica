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

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__first_reply_breach_count_by_agent %}
Number of FRT breached by the agent on the ticket on each day.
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

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__first_reply_breach_unfulfilled_eod_count_by_agent %}
Number of FRT breaches by the agent on the ticket on each day, that are still unfulfilled at the end of the day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__next_reply_breach_unfulfilled_eod_count_by_agent %}
Number of NRT breaches by the agent on the ticket on each day, that are still unfulfilled at the end of the day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__requester_wait_time_breach_unfulfilled_eod_count_by_agent %}
Number of Requester Wait Time breaches by the agent on the ticket on each day, that are still unfulfilled at the end of the day (should never be more than 1)
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__resolution_time_breach_unfulfilled_eod_count_by_agent %}
Number of Resolution Time breaches by the agent on the ticket on each day, that are still unfulfilled at the end of the day. (should never be more than 1)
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
Number of public comments made by the agent on this ticket on each day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__internal_comment_count_by_agent %}
Number of internal comments made by the agent on this ticket on each day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__is_first_escalated_by_agent %}
Boolean to indicate the date that the ticket was first escalated and by which agent (the assignee at the time of escalation)
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__days_since_frt_first_breached_and_still_unreplied %}
Number of days since FRT breach has been flagged on this ticket. This is 0 on the day that the FRT is breached, then increases by 1 each day until the breach is fulfilled (ie. an agent replies to the customer).
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__days_since_nrt_first_breached_and_still_unreplied %}
Number of days since NRT breach has been flagged on this ticket. This is 0 on the day that the NRT is breached, then increases by 1 each day until the breach is fulfilled (ie. an agent replies to the customer).
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__days_since_tpt_first_breached_and_still_unsolved %}
Number of days since TPT breach has been flagged on this ticket. This is 0 on the day that the TPT is breached, then increases by 1 each day until the breach is fulfilled (ie. the ticket is solved and not reopened).
On the days that the ticket is solved at the end of the day, this field is null.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__business_days_since_frt_first_breached_and_still_unreplied %}
Number of business days since FRT breach has been flagged on this ticket. This is 0 on the day that the FRT is breached, then increases by 1 each business day until the breach is fulfilled (ie. an agent replies to the customer). At the weekend, the count is paused and does not increase, although is still populated.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__business_days_since_nrt_first_breached_and_still_unreplied %}
Number of business days since NRT breach has been flagged on this ticket. This is 0 on the day that the NRT is breached, then increases by 1 each business day until the breach is fulfilled (ie. an agent replies to the customer). At the weekend, the count is paused and does not increase, although is still populated.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__business_days_since_tpt_first_breached_and_still_unsolved %}
Number of business days since TPT breach has been flagged on this ticket. This is 0 on the day that the TPT is breached, then increases by 1 each business day until the breach is fulfilled (ie. the ticket is solved and not reopened). At the weekend, the count is paused and does not increase, although is still populated.
On the days that the ticket is solved at the end of the day, this field is null.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__first_reply_time_sla_fulfilled_count_by_agent %}
Number of FRT SLAs fulfilled by the agent on the ticket on each day. These are basically FRT replies sent by the agent, regardless of whether the SLA is adhered to or not.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__next_reply_time_sla_fulfilled_count_by_agent %}
Number of NRT SLAs fulfilled by the agent on the ticket on each day. These are basically NRT replies sent by the agent, regardless of whether the SLA is adhered to or not.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__requester_wait_time_sla_fulfilled_count_by_agent %}
Number of Requester Wait Time SLAs fulfilled by the agent on the ticket on each day. These are the number of tickets solved that are assigned to the agent at the time the ticket is solved, regardless of whether the SLA is adhered to or not.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__resolution_time_sla_fulfilled_count_by_agent %}
Number of Resolution Time SLAs fulfilled by the agent on the ticket on each day. These are the number of tickets solved that are assigned to the agent at the time the ticket is solved, regardless of whether the SLA is adhered to or not.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__first_reply_time_sla_breached_fulfilled_count_by_agent %}
Number of FRT SLAs fulfilled by the agent on the ticket on each day, that were also breached by the agent. These are basically FRT replies sent by the agent that do not meet the SLA.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__next_reply_time_sla_breached_fulfilled_count_by_agent %}
Number of NRT SLAs fulfilled by the agent on the ticket on each day, that were also breached by the agent. These are basically NRT replies sent by the agent that do not meet the SLA.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__requester_wait_time_sla_breached_fulfilled_count_by_agent %}
Number of Requester Wait Time SLAs fulfilled by the agent on the ticket on each day, that were also breached by the agent. These are the number of tickets solved outside the SLA that are assigned to the agent at the time the ticket is solved.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__resolution_time_sla_breached_fulfilled_count_by_agent %}
Number of Resolution Time SLAs fulfilled by the agent on the ticket on each day, that were also breached by the agent. These are the number of tickets solved outside the SLA that are assigned to the agent at the time the ticket is solved.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__total_business_seconds_used_to_fulfill_frt %}
Total number of business seconds taken by the agent to fulfill FRT across all tickets on this day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__total_business_seconds_used_to_fulfill_nrt %}
Total number of business seconds taken by the agent to fulfill NRT across all tickets on this day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__total_business_seconds_used_to_fulfill_tpt %}
Total number of business seconds taken by the agent to fulfill TPT across all tickets on this day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__total_business_seconds_used_to_fulfill_trt %}
Total number of business seconds taken by the agent to fulfill TRT across all tickets on this day.
{% enddocs %}
