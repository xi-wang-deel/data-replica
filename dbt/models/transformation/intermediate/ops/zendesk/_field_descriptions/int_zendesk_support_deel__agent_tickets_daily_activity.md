 # int_zendesk_support_deel__agent_tickets_daily_activity

# IDs
{% docs int_zendesk_support_deel__agent_tickets_daily_activity__ticket_agent_day_key %}
A unique surrogate key for a combination of a ticket, an agent, and a day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__agent_user_id %}
Unique ID of the user that is actioning on a ticket eg. breached SLA, solved ticket etc.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__eod_assigned_agent_id %}
The ID of the agent assigned to the ticket at the end of the day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__eod_group_id %}
The ID of the group the ticket was assigned to at the end of the day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__agent_day_key %}
A unique surrogate key for a combination of an agent and a day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__ticket_day_key %}
A unique surrogate key for a combination of a ticket and a day.
{% enddocs %}

---
# Strings
{% docs int_zendesk_support_deel__agent_tickets_daily_activity__eod_status %}
The status of the ticket at the end of the day (e.g., solved, closed, open).
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__eod_assigned_agent_name %}
The name of the agent assigned to the ticket at the end of the day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__eod_group_name %}
The name of the group the ticket was assigned to at the end of the day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__eod_group_category %}
The category of the group the ticket was assigned to at the end of the day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__eod_group_subcategory %}
The subcategory of the group the ticket was assigned to at the end of the day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__agent_activity_types %}
A comma-separated list of activity types the agent performed on the ticket for that day (e.g., 'assigned', 'solved', 'comment').
{% enddocs %}

---
# Dates
{% docs int_zendesk_support_deel__agent_tickets_daily_activity__d_date %}
The date of the activity.
{% enddocs %}

---
# Numerics
{% docs int_zendesk_support_deel__agent_tickets_daily_activity__d_day_number %}
The day of the week as a number.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__days_since_created %}
The number of days that have passed since the ticket was created.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__days_since_first_escalated %}
The number of days that have passed since the ticket was first escalated.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__ticket_times_reopened %}
The total number of times the ticket has been reopened.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__ticket_times_reopened_by_end_user %}
The number of times the ticket was reopened by an end-user.
{% enddocs %}

---
# a.Metric timings
{% docs int_zendesk_support_deel__agent_tickets_daily_activity__total_business_seconds_used_to_fulfill_frt_by_agent %}
The total business seconds used by the agent to fulfill the First Reply Time (FRT) SLA for the ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__total_business_seconds_used_to_fulfill_nrt_by_agent %}
The total business seconds used by the agent to fulfill the Next Reply Time (NRT) SLA for the ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__total_business_seconds_used_to_fulfill_rt_by_agent %}
The total business seconds used by the agent to fulfill the  Reply Time (FRT+NRT) SLA for the ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__total_business_seconds_used_to_fulfill_tpt_by_agent %}
The total business seconds used by the agent to fulfill the Total Public Reply Time (TPT) SLA for the ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__total_business_seconds_used_to_fulfill_trt_by_agent %}
The total business seconds used by the agent to fulfill the Total Reply Time (TRT) SLA for the ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__total_business_seconds_used_to_fulfill_speed_of_answer_by_agent %}
The total business seconds used by the agent to fulfill the Speed of Answer SLA for the ticket.
{% enddocs %}

---
# b. SLA breaches and fulfillments
{% docs int_zendesk_support_deel__agent_tickets_daily_activity__first_reply_time_sla_fulfilled_count_by_agent %}
The number of times the First Reply Time (FRT) SLA was fulfilled by the agent on the ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__next_reply_time_sla_fulfilled_count_by_agent %}
The number of times the Next Reply Time (NRT) SLA was fulfilled by the agent on the ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__requester_wait_time_sla_fulfilled_count_by_agent %}
The number of times the Requester Wait Time (RWT) SLA was fulfilled by the agent on the ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__resolution_time_sla_fulfilled_count_by_agent %}
The number of times the Resolution Time (RT) SLA was fulfilled by the agent on the ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__first_reply_time_sla_breached_fulfillment_count_by_agent %}
The number of times the First Reply Time (FRT) SLA was breached but then fulfilled by the agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__next_reply_time_sla_breached_fulfillment_count_by_agent %}
The number of times the Next Reply Time (NRT) SLA was breached but then fulfilled by the agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__requester_wait_time_sla_breached_fulfillment_count_by_agent %}
The number of times the Requester Wait Time (RWT) SLA was breached but then fulfilled by the agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__resolution_time_sla_breached_fulfillment_count_by_agent %}
The number of times the Resolution Time (RT) SLA was breached but then fulfilled by the agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__first_reply_time_fulfilled_instances_by_agent %}
The number of instances where the First Reply Time (FRT) SLA was fulfilled by the agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__next_reply_time_fulfilled_instances_by_agent %}
The number of instances where the Next Reply Time (NRT) SLA was fulfilled by the agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__reply_time_fulfilled_instances_by_agent %}
The number of instances where the  Reply Time (FRT + NRT) SLA was fulfilled by the agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__requester_wait_time_fulfilled_instances_by_agent %}
The number of instances where the Requester Wait Time (RWT) SLA was fulfilled by the agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__resolution_time_fulfilled_instances_by_agent %}
The number of instances where the Resolution Time (RT) SLA was fulfilled by the agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__speed_of_answer_fulfilled_instances_by_agent %}
The number of instances where the Speed of Answer SLA was fulfilled by the agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__first_reply_breach_count_by_agent %}
The number of times the First Reply Time (FRT) SLA was breached by the agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__next_reply_breach_count_by_agent %}
The number of times the Next Reply Time (NRT) SLA was breached by the agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__requester_wait_time_breach_count_by_agent %}
The number of times the Requester Wait Time (RWT) SLA was breached by the agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__resolution_time_breach_count_by_agent %}
The number of times the Resolution Time (RT) SLA was breached by the agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__periodic_update_time_breach_count_by_agent %}
The number of times the Periodic Update Time SLA was breached by the agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__first_reply_breach_unfulfilled_eod_count_by_agent %}
The number of First Reply Time (FRT) SLA breaches that were unfulfilled at the end of the day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__next_reply_breach_unfulfilled_eod_count_by_agent %}
The number of Next Reply Time (NRT) SLA breaches that were unfulfilled at the end of the day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__requester_wait_time_breach_unfulfilled_eod_count_by_agent %}
The number of Requester Wait Time (RWT) SLA breaches that were unfulfilled at the end of the day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__resolution_time_breach_unfulfilled_eod_count_by_agent %}
The number of Resolution Time (RT) SLA breaches that were unfulfilled at the end of the day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__first_reply_time_activations %}
The number of First Reply Time (FRT) SLA activations for the ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__next_reply_time_activations %}
The number of Next Reply Time (NRT) SLA activations for the ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__requester_wait_time_activations %}
The number of Requester Wait Time (RWT) SLA activations for the ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__resolution_time_activations %}
The number of Resolution Time (RT) SLA activations for the ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__first_reply_time_sla_not_breached_fulfillment_count_by_agent %}
The number of times the First Reply Time (FRT) SLA was fulfilled without a breach by the agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__next_reply_time_sla_not_breached_fulfillment_count_by_agent %}
The number of times the Next Reply Time (NRT) SLA was fulfilled without a breach by the agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__requester_wait_time_sla_not_breached_fulfillment_count_by_agent %}
The number of times the Requester Wait Time (RWT) SLA was fulfilled without a breach by the agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__resolution_time_sla_not_breached_fulfillment_count_by_agent %}
The number of times the Resolution Time (RT) SLA was fulfilled without a breach by the agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__periodic_update_time_sla_not_breached_fulfillment_count_by_agent %}
The number of times the Periodic Update Time SLA was fulfilled without a breach by the agent.
{% enddocs %}

---
# c.changes on ticket
{% docs int_zendesk_support_deel__agent_tickets_daily_activity__times_solved_by_agent %}
The number of times the agent solved the ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__times_assigned_to_agent %}
The number of times the ticket was assigned to the agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__times_handled_by_agent %}
The number of times the ticket was handled by the agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__productivity_actions_by_agent %}
The total number of productivity actions (e.g., public/private comments) performed by the agent.
{% enddocs %}

---
# d. Comment count
{% docs int_zendesk_support_deel__agent_tickets_daily_activity__public_comment_count_by_agent %}
The number of public comments made by the agent on the ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__internal_comment_count_by_agent %}
The number of internal comments made by the agent on the ticket.
{% enddocs %}

---
# e. CSAT, AISAT and QA
{% docs int_zendesk_support_deel__agent_tickets_daily_activity__ticket_csat_score_for_agent %}
The CSAT (Customer Satisfaction) score for the ticket, attributed to the agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__ticket_aisat_score_for_agent %}
The AISAT (Agent Internal Satisfaction) score for the ticket, attributed to the agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__agent_qa_score %}
The QA (Quality Assurance) score for the agent's work on the ticket.
{% enddocs %}

---
# f. Escalations
{% docs int_zendesk_support_deel__agent_tickets_daily_activity__escalations_to_zd_by_agent %}
The number of times the agent escalated the ticket to another Zendesk group.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__escalations_to_jira_by_agent %}
The number of times the agent escalated the ticket to Jira.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__incorrect_escalations_to_zd_by_agent %}
The number of times the agent incorrectly escalated the ticket to another Zendesk group.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__incorrect_escalations_to_jira_by_agent %}
The number of times the agent incorrectly escalated the ticket to Jira.
{% enddocs %}

---
# g. Internal help
{% docs int_zendesk_support_deel__agent_tickets_daily_activity__ih_requests_by_agent %}
The number of internal help requests made by the agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__assistance_ih_requests_by_agent %}
The number of internal help requests for assistance made by the agent.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__reassignment_ih_requests_by_agent %}
The number of internal help requests for reassignment made by the agent.
{% enddocs %}

---
# Falcon flags
{% docs int_zendesk_support_deel__agent_tickets_daily_activity__days_since_frt_first_breached_and_still_unreplied %}
The number of days since the First Reply Time (FRT) SLA first breached and the ticket is still unreplied.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__days_since_nrt_first_breached_and_still_unreplied %}
The number of days since the Next Reply Time (NRT) SLA first breached and the ticket is still unreplied.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__days_since_tpt_first_breached_and_still_unsolved %}
The number of days since the Total Public Reply Time (TPT) SLA first breached and the ticket is still unsolved.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__business_days_since_frt_first_breached_and_still_unreplied %}
The number of business days since the First Reply Time (FRT) SLA first breached and the ticket is still unreplied.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__business_days_since_nrt_first_breached_and_still_unreplied %}
The number of business days since the Next Reply Time (NRT) SLA first breached and the ticket is still unreplied.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__business_days_since_tpt_first_breached_and_still_unsolved %}
The number of business days since the Total Public Reply Time (TPT) SLA first breached and the ticket is still unsolved.
{% enddocs %}

---
# Booleans
{% docs int_zendesk_support_deel__agent_tickets_daily_activity__is_ticket_created %}
A flag indicating whether the ticket was created on this day.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__was_first_solved_by_agent %}
A flag indicating whether the agent was the first to solve the ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__was_finally_solved_by_agent %}
A flag indicating whether the agent was the last to solve the ticket before it was closed.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__was_first_escalated_by_agent %}
A flag indicating whether the agent was the first to escalate the ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__has_qa %}
A flag indicating whether the ticket has a QA evaluation.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__is_qa_passed %}
A flag indicating whether the QA evaluation for the ticket passed.
{% enddocs %}

{% docs int_zendesk_support_deel__agent_tickets_daily_activity__is_agent_assigned %}
A flag indicating whether an agent was assigned to the ticket on this day.
{% enddocs %}
