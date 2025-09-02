# int_zendesk_support_deel__agent_tickets_sla_daily_activity

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__sla_agent_user_id %}
Unique ID of the user that is actioning on a ticket eg. breached SLA, fulfilled SLA
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__ticket_id %}

{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__business_days_since_frt_first_breached_and_still_unreplied %}
Number of business days since FRT breach has been flagged on this ticket. This is 0 on the day that the FRT is breached, then increases by 1 each business day until the breach is fulfilled (ie. an agent replies to the customer). At the weekend, the count is paused and does not increase, although is still populated.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__business_days_since_nrt_first_breached_and_still_unreplied %}
Number of business days since NRT breach has been flagged on this ticket. This is 0 on the day that the NRT is breached, then increases by 1 each business day until the breach is fulfilled (ie. an agent replies to the customer). At the weekend, the count is paused and does not increase, although is still populated.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__business_days_since_tpt_first_breached_and_still_unsolved %}
Number of business days since TPT breach has been flagged on this ticket. This is 0 on the day that the TPT is breached, then increases by 1 each business day until the breach is fulfilled (ie. the ticket is solved and not reopened). At the weekend, the count is paused and does not increase, although is still populated.
On the days that the ticket is solved at the end of the day, this field is null.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__days_since_frt_first_breached_and_still_unreplied %}
Number of days since FRT breach has been flagged on this ticket. This is 0 on the day that the FRT is breached, then increases by 1 each day until the breach is fulfilled (ie. an agent replies to the customer).
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__days_since_nrt_first_breached_and_still_unreplied %}
Number of days since NRT breach has been flagged on this ticket. This is 0 on the day that the NRT is breached, then increases by 1 each day until the breach is fulfilled (ie. an agent replies to the customer).
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__days_since_tpt_first_breached_and_still_unsolved %}
Number of days since TPT breach has been flagged on this ticket. This is 0 on the day that the TPT is breached, then increases by 1 each day until the breach is fulfilled (ie. the ticket is solved and not reopened).
On the days that the ticket is solved at the end of the day, this field is null.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__first_reply_breach_count_by_agent %}
Number of FRT breached by the agent on the ticket on each day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__first_reply_breach_unfulfilled_eod_count_by_agent %}
Number of FRT breaches by the agent on the ticket on each day, that are still unfulfilled at the end of the day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__first_reply_time_activations %}
Number of FRT SLAs activated on this day, not linked to a particular agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__first_reply_time_sla_breached_fulfillment_count_by_agent %}
Number of FRT SLAs fulfilled by the agent on the ticket on each day, that were also breached by the agent. These are basically FRT replies sent by the agent that do not meet the SLA.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__first_reply_time_sla_fulfilled_count_by_agent %}
Number of FRT SLAs fulfilled by the agent on the ticket on each day. These are basically FRT replies sent by the agent, regardless of whether the SLA is adhered to or not.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__next_reply_breach_count_by_agent %}
Number of NRT breached by the agent on the ticket on each day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__next_reply_breach_unfulfilled_eod_count_by_agent %}
Number of NRT breaches by the agent on the ticket on each day, that are still unfulfilled at the end of the day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__next_reply_time_activations %}
Number of NRT slas activated on this day - not linked to a particular agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__next_reply_time_sla_breached_fulfillment_count_by_agent %}
Number of NRT SLAs fulfilled by the agent on the ticket on each day, that were also breached by the agent. These are basically NRT replies sent by the agent that do not meet the SLA.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__next_reply_time_sla_fulfilled_count_by_agent %}
Number of NRT SLAs fulfilled by the agent on the ticket on each day. These are basically NRT replies sent by the agent, regardless of whether the SLA is adhered to or not.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__requester_wait_time_activations %}
Number of TPT SLAs activated on this day, not linked to a particular agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__requester_wait_time_breach_count_by_agent %}
Number of Requester Wait Time breached by the agent on the ticket on each day (should never be more than 1)
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__requester_wait_time_breach_unfulfilled_eod_count_by_agent %}
Number of Requester Wait Time breaches by the agent on the ticket on each day, that are still unfulfilled at the end of the day (should never be more than 1)
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__requester_wait_time_sla_breached_fulfillment_count_by_agent %}
Number of Requester Wait Time SLAs fulfilled by the agent on the ticket on each day, that were also breached by the agent. These are the number of tickets solved outside the SLA that are assigned to the agent at the time the ticket is solved.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__requester_wait_time_sla_fulfilled_count_by_agent %}
Number of Requester Wait Time SLAs fulfilled by the agent on the ticket on each day. These are the number of tickets solved that are assigned to the agent at the time the ticket is solved, regardless of whether the SLA is adhered to or not.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__resolution_time_activations %}
Number of TRT SLAs activated on this day, not linked to a particular agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__resolution_time_breach_count_by_agent %}
Number of Resolution Time breached by the agent on the ticket on each day (should never be more than 1)
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__resolution_time_breach_unfulfilled_eod_count_by_agent %}
Number of Resolution Time breaches by the agent on the ticket on each day, that are still unfulfilled at the end of the day. (should never be more than 1)
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__resolution_time_sla_breached_fulfillment_count_by_agent %}
Number of Resolution Time SLAs fulfilled by the agent on the ticket on each day, that were also breached by the agent. These are the number of tickets solved outside the SLA that are assigned to the agent at the time the ticket is solved.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__resolution_time_sla_fulfilled_count_by_agent %}
Number of Resolution Time SLAs fulfilled by the agent on the ticket on each day. These are the number of tickets solved that are assigned to the agent at the time the ticket is solved, regardless of whether the SLA is adhered to or not.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__sla_activity_types %}
List of activity types done by this agent on this ticket on this day; breach, fulfillment, activation, overdue
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__ticket_agent_day_key %}
Unique key on a ticket x agent x day granularity. Formed using 'date', 'agent_user_id' and 'ticket_id'.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__total_business_seconds_used_to_fulfill_frt %}
Total number of business seconds taken by the agent to fulfill FRT across all tickets on this day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__total_business_seconds_used_to_fulfill_nrt %}
Total number of business seconds taken by the agent to fulfill NRT across all tickets on this day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__total_business_seconds_used_to_fulfill_tpt %}
Total number of business seconds taken by the agent to fulfill TPT across all tickets on this day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__total_business_seconds_used_to_fulfill_trt %}
Total number of business seconds taken by the agent to fulfill TRT across all tickets on this day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__total_business_seconds_used_to_fulfill_speed_of_answer %}
Total number of business seconds taken by the agent to fulfill speed of answer across all tickets on this day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__d_date %}
Date spine.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__first_reply_time_sla_not_breached_fulfillment_count_by_agent %}
Number of FRT SLAs fulfilled by the agent on the ticket on each day, that were also NOT breached by this agent. 
These are basically the replies sent by the agent on this day that did not breach an SLA, either because the SLA was already breached by someone else, or because they replied within the target time.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__next_reply_time_sla_not_breached_fulfillment_count_by_agent %}
Number of NRT SLAs fulfilled by the agent on the ticket on each day, that were also NOT breached by this agent. 
These are basically the replies sent by the agent on this day that did not breach an SLA, either because the SLA was already breached by someone else, or because they replied within the target time.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__requester_wait_time_sla_not_breached_fulfillment_count_by_agent %}
Number of TPT SLAs fulfilled by the agent on the ticket on each day, that were also NOT breached by this agent. 
These are the number of tickets that are solved by the agent that were either already breached by someone else, or solved within the target time.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__resolution_time_sla_not_breached_fulfillment_count_by_agent %}
Number of TRT SLAs fulfilled by the agent on the ticket on each day, that were also NOT breached by this agent. 
These are the number of tickets that are solved by the agent that were either already breached by someone else, or solved within the target time.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__first_reply_time_fulfilled_instances_by_agent %}
Number of FRT metric instances fulfilled by the agent on the ticket on each day.
These do not necessarily have an SLA target and can be used to calculate average times
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__next_reply_time_fulfilled_instances_by_agent %}
Number of NRT metric instances fulfilled by the agent on the ticket on each day.
These do not necessarily have an SLA target and can be used to calculate average times
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__requester_wait_time_fulfilled_instances_by_agent %}
Number of TPT metric instances fulfilled by the agent on the ticket on each day.
These do not necessarily have an SLA target and can be used to calculate average times
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__resolution_time_fulfilled_instances_by_agent %}
Number of TRT metric instances fulfilled by the agent on the ticket on each day.
These do not necessarily have an SLA target and can be used to calculate average times
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__speed_of_answer_fulfilled_instances_by_agent %}
Number of Speed of Answer metric instances fulfilled by the agent on the ticket on each day.
These do not necessarily have an SLA target and can be used to calculate average times
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__ih_requests_by_agent %}
Number of internal help requests made by this agent on this day. Agent is indicated by the submitter on the internal help ticket
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__assistance_ih_requests_by_agent %}
Number of internal help requests of the assistance type made by this agent on this day. Agent is indicated by the submitter on the internal help ticket
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__reassignment_ih_requests_by_agent %}
Number of internal help requests of the reassignment type made by this agent on this day. Agent is indicated by the submitter on the internal help ticket
{% enddocs %}