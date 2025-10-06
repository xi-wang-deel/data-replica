# int_zendesk_support_deel__agent_tickets_sla_daily_activity

## IDs

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__ticket_agent_day_key %}
Combination of the `date`, `ticket_id`, and `sla_agent_user_id` to create a unique primary key.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__sla_agent_user_id %}
Unique ID of the user that is actioning on a ticket eg. breached SLA, fulfilled SLA
{% enddocs %}

## Strings

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__sla_activity_types %}
List of activity types done by this agent on this ticket on this day; breach, fulfillment, activation, overdue
{% enddocs %}

## Dates

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__d_date %}
Date spine.
{% enddocs %}

## Numerics

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__first_reply_time_fulfilled_instances_by_agent %}
The number of times the First Reply Time (FRT) SLA was fulfilled by this agent on the ticket on this day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__next_reply_time_fulfilled_instances_by_agent %}
The number of times the Next Reply Time (NRT) SLA was fulfilled by this agent on the ticket on this day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__reply_time_fulfilled_instances_by_agent %}
The number of times the Reply Time (RT) SLA was fulfilled by this agent on the ticket on this day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__requester_wait_time_fulfilled_instances_by_agent %}
The number of times the Requester Wait Time (RWT) SLA was fulfilled by this agent on the ticket on this day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__resolution_time_fulfilled_instances_by_agent %}
The number of times the Resolution Time (RT) SLA was fulfilled by this agent on the ticket on this day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__speed_of_answer_fulfilled_instances_by_agent %}
The number of times the Speed of Answer (SOA) SLA was fulfilled by this agent on the ticket on this day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__total_business_seconds_used_to_fulfill_frt %}
The total number of business seconds used to fulfill the First Reply Time (FRT) SLA.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__total_business_seconds_used_to_fulfill_nrt %}
The total number of business seconds used to fulfill the Next Reply Time (NRT) SLA.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__total_business_seconds_used_to_fulfill_rt %}
The total number of business seconds used to fulfill the Reply Time (RT) SLA.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__total_business_seconds_used_to_fulfill_tpt %}
The total number of business seconds used to fulfill the Third Party Time (TPT) SLA.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__total_business_seconds_used_to_fulfill_trt %}
The total number of business seconds used to fulfill the Total Resolution Time (TRT) SLA.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__total_business_seconds_used_to_fulfill_speed_of_answer %}
The total number of business seconds used to fulfill the Speed of Answer (SOA) SLA.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__first_reply_time_sla_fulfilled_count_by_agent %}
The number of First Reply Time (FRT) SLAs fulfilled by the agent on the ticket on each day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__next_reply_time_sla_fulfilled_count_by_agent %}
The number of Next Reply Time (NRT) SLAs fulfilled by the agent on the ticket on each day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__requester_wait_time_sla_fulfilled_count_by_agent %}
The number of Requester Wait Time (RWT) SLAs fulfilled by the agent on the ticket on each day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__resolution_time_sla_fulfilled_count_by_agent %}
The number of Resolution Time (RT) SLAs fulfilled by the agent on the ticket on each day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__first_reply_breach_count_by_agent %}
The number of First Reply (FRT) breaches by the agent on the ticket on each day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__next_reply_breach_count_by_agent %}
The number of Next Reply (NRT) breaches by the agent on the ticket on each day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__requester_wait_time_breach_count_by_agent %}
The number of Requester Wait Time (RWT) breaches by the agent on the ticket on each day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__resolution_time_breach_count_by_agent %}
The number of Resolution Time (RT) breaches by the agent on the ticket on each day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__periodic_update_time_breach_count_by_agent %}
The number of Periodic Update Time (PUT) breaches by the agent on the ticket on each day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__first_reply_time_sla_breached_fulfillment_count_by_agent %}
The number of First Reply Time (FRT) SLAs fulfilled by the agent on the ticket on each day, that were also breached by this agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__next_reply_time_sla_breached_fulfillment_count_by_agent %}
The number of Next Reply Time (NRT) SLAs fulfilled by the agent on the ticket on each day, that were also breached by this agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__requester_wait_time_sla_breached_fulfillment_count_by_agent %}
The number of Requester Wait Time (RWT) SLAs fulfilled by the agent on the ticket on each day, that were also breached by this agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__resolution_time_sla_breached_fulfillment_count_by_agent %}
The number of Resolution Time (RT) SLAs fulfilled by the agent on the ticket on each day, that were also breached by this agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__first_reply_breach_unfulfilled_eod_count_by_agent %}
The number of FRT breaches by the agent on the ticket on each day, that are still unfulfilled at the end of the day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__next_reply_breach_unfulfilled_eod_count_by_agent %}
Number of NRT breaches by the agent on the ticket on each day, that are still unfulfilled at the end of the day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__requester_wait_time_breach_unfulfilled_eod_count_by_agent %}
The number of RWT breaches by the agent on the ticket on each day, that are still unfulfilled at the end of the day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__resolution_time_breach_unfulfilled_eod_count_by_agent %}
The number of RT breaches by the agent on the ticket on each day, that are still unfulfilled at the end of the day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__first_reply_time_activations %}
The number of First Reply Time (FRT) SLA activations on the ticket on this day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__next_reply_time_activations %}
The number of Next Reply Time (NRT) SLA activations on the ticket on this day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__requester_wait_time_activations %}
The number of Requester Wait Time (RWT) SLA activations on the ticket on this day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__resolution_time_activations %}
The number of Resolution Time (RT) SLA activations on the ticket on this day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__first_reply_time_sla_not_breached_fulfillment_count_by_agent %}
The number of First Reply Time (FRT) SLAs fulfilled by the agent on the ticket on each day, that were NOT breached by this agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__next_reply_time_sla_not_breached_fulfillment_count_by_agent %}
The number of Next Reply Time (NRT) SLAs fulfilled by the agent on the ticket on each day, that were NOT breached by this agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__requester_wait_time_sla_not_breached_fulfillment_count_by_agent %}
The number of Requester Wait Time (RWT) SLAs fulfilled by the agent on the ticket on each day, that were NOT breached by this agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__resolution_time_sla_not_breached_fulfillment_count_by_agent %}
Number of TRT SLAs fulfilled by the agent on the ticket on each day, that were also NOT breached by this agent.
These are the number of tickets that are solved by the agent that were either already breached by someone else, or solved within the target time.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__periodic_update_time_sla_not_breached_fulfillment_count_by_agent %}
The number of Periodic Update Time (PUT) SLAs fulfilled by the agent on the ticket on each day, that were NOT breached by this agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__days_since_frt_first_breached_and_still_unreplied %}
The number of calendar days since the First Reply Time (FRT) SLA first breached and the ticket is still unreplied.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__days_since_nrt_first_breached_and_still_unreplied %}
The number of calendar days since the Next Reply Time (NRT) SLA first breached and the ticket is still unreplied.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__days_since_tpt_first_breached_and_still_unsolved %}
The number of calendar days since the Third Party Time (TPT) SLA first breached and the ticket is still unsolved.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__business_days_since_frt_first_breached_and_still_unreplied %}
The number of business days since the First Reply Time (FRT) SLA first breached and the ticket is still unreplied.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__business_days_since_nrt_first_breached_and_still_unreplied %}
The number of business days since the Next Reply Time (NRT) SLA first breached and the ticket is still unreplied.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_sla_daily_activity__business_days_since_tpt_first_breached_and_still_unsolved %}
Number of business days since TPT breach has been flagged on this ticket. This is 0 on the day that the TPT is breached, then increases by 1 each business day until the breach is fulfilled (ie. the ticket is solved and not reopened). At the weekend, the count is paused and does not increase, although is still populated.
On the days that the ticket is solved at the end of the day, this field is null.
{% enddocs %}

