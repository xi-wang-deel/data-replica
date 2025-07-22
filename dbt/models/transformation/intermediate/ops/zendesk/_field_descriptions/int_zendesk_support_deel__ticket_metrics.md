# int_zendesk_support_deel__ticket_metrics

{% docs int_zendesk_support_deel__ticket_metrics__ticket_id %}

{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__agent_work_time_business_seconds %}
Number of business minutes (excludes weekends) used to fulfill the agent_work_time SLA on this ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__agent_work_time_calendar_seconds %}
Number of calendar minutes (includes weekends) used to fulfill the agent_work_time SLA on this ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__agent_work_time_sla_breaches %}
Number of agent_work_time SLA breaches on this ticket. Should be no more than 1.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__agent_work_time_sla_instances %}
Number of agent_work_time SLA instances on this ticket. Should be no more than 1.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__agent_work_time_sla_name %}
Name of the SLA that is measuring agent_work_time on this ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__agent_work_time_sla_target_in_minutes %}
Target of the agent_work_time SLA in minutes
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__total_next_reply_time_business_seconds %}
Total number of business minutes (excludes weekends) used to fulfill next_reply_time across this ticket
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__total_next_reply_time_calendar_seconds %}
Total number of calendar seconds (includes weekends) used to fulfill next_reply_time across this ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__total_periodic_update_time_business_seconds %}
Average number of business minutes (excludes weekends) used to fulfill periodic_update_time across this ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__total_periodic_update_time_calendar_seconds %}
Average number of calendar minutes (includes weekends) used to fulfill periodic_update_time across this ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__first_reply_time_business_seconds %}
Number of business seconds (excludes weekends) used to fulfill the first_reply_time SLA on this ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__first_reply_time_calendar_seconds %}
Number of calendar seconds (includes weekends) used to fulfill the first_reply_time SLA on this ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__first_reply_time_sla_breaches %}
Number of first_reply_time SLA breaches on this ticket. Should be no more than 1.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__first_reply_time_sla_instances %}
Number of first_reply_time SLA instances on this ticket. Should be no more than 1.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__first_reply_time_sla_name %}
Name of the SLA used to measure the first_reply_time SLA
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__first_reply_time_sla_target_in_minutes %}
Target of the first_reply_time SLA in minutes
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__has_agent_work_time_sla_target %}
Boolean to indicate if an agent_work_time SLA is applied to this ticket
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__has_first_reply_time_sla_target %}
Boolean to indicate if an first_reply_time SLA is applied to this ticket
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__has_next_reply_time_sla_target %}
Boolean to indicate if an next_reply_time SLA is applied to this ticket
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__has_periodic_update_time_sla_target %}
Boolean to indicate if an periodic_update_time SLA is applied to this ticket
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__has_requester_wait_time_sla_target %}
Boolean to indicate if an requester_wait_time SLA is applied to this ticket
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__has_resolution_time_sla_target %}
Boolean to indicate if an resolution_time SLA is applied to this ticket
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__is_agent_work_time_last_breach_still_unfulfilled %}
Boolean to indicate if the agent_work_time SLA is still breached
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__is_agent_work_time_sla_target_in_business_hours %}
Boolean to indicate if the agent_work_time SLA target is in business hours (true if business hours, false if calendar hours, null if no target)
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__is_core_sla_policy_applied_to_ticket %}
Boolean to indicate if one of the SLAs we consider as 'core' is applied to the ticket. These are
'L2 SLA',
'5 Days - Long Process SLA',
'Support SLA (Client & Country Chats)',
'Support SLA (Client & Country Emails)',
'Support SLA (Client & Country Emails) (For Internal Help)',
'Support SLA (Core Emails)',
'Support SLA (Core Emails) (For Internal Help)',
'Support SLA (Core chats)',
'Support L1 Reopenings',
'SLA 2.0 with Priority L2/3 (L2 & Country L2 Emails)',
'SLA 2.0 with Priority L1 (Core, Client and Country L1 Emails)'
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__is_first_reply_time_last_breach_still_unfulfilled %}
Boolean to indicate if the first_reply_time SLA is still breached
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__is_first_reply_time_sla_target_in_business_hours %}
Boolean to indicate if the first_reply_time SLA target is in business hours (true if business hours, false if calendar hours, null if no target)
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__is_next_reply_time_last_breach_still_unfulfilled %}
Boolean to indicate if the most recent next_reply_time breach SLA is still breached
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__is_next_reply_time_sla_target_in_business_hours %}
Boolean to indicate if the next_reply_time SLA target is in business hours (true if business hours, false if calendar hours, null if no target)
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__is_periodic_update_time_last_breach_still_unfulfilled %}
Boolean to indicate if the most recent periodic_update_time breach SLA is still breached
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__is_periodic_update_time_sla_target_in_business_hours %}
Boolean to indicate if the periodic_update_time SLA target is in business hours (true if business hours, false if calendar hours, null if no target)
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__is_requester_wait_time_last_breach_still_unfulfilled %}
Boolean to indicate if the requester_wait_time SLA is still breached
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__is_requester_wait_time_sla_target_in_business_hours %}
Boolean to indicate if the requester_wait_time SLA target is in business hours (true if business hours, false if calendar hours, null if no target)
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__is_resolution_time_last_breach_still_unfulfilled %}
Boolean to indicate if the resolution_time SLA is still breached
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__is_resolution_time_sla_target_in_business_hours %}
Boolean to indicate if the resolution_time SLA target is in business hours (true if business hours, false if calendar hours, null if no target)
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__is_sla_policy_applied_to_ticket %}
Boolean to indicate if any SLA policy is applied to this ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__next_reply_time_sla_breaches %}
Number of next_reply_time SLA breaches on this ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__next_reply_time_sla_instances %}
Number of next_reply_time SLA instances on this ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__next_reply_time_sla_name %}
Name of the SLA measuring next_reply_time on the ticket
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__next_reply_time_sla_target_in_minutes %}
Target of the next_reply_time SLA in minutes
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__periodic_update_time_sla_breaches %}
Number of periodic_update_time SLA breaches on this ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__periodic_update_time_sla_instances %}
Number of periodic_update_time SLA instances on this ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__periodic_update_time_sla_name %}
Name of the SLA measuring periodic_update_time on this ticket
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__periodic_update_time_sla_target_in_minutes %}
Target of the periodic_update_time SLA in minutes
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__requester_wait_time_business_seconds %}
Number of business minutes (excludes weekends) used to fulfill the requester_wait_time SLA on this ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__requester_wait_time_calendar_seconds %}
Number of calendar minutes (includes weekends) used to fulfill the requester_wait_time SLA on this ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__speed_of_answer_business_seconds %}
Number of business seconds (excludes weekends) used to fulfill speed of answer on this ticket.
This is calculated as the time until the first agent message, from the moment THAT agent is assigned to the ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__speed_of_answer_calendar_seconds %}
Number of calendar seconds (includes weekends) used to fulfill speed of answer on this ticket.
This is calculated as the time until the first agent message, from the moment THAT agent is assigned to the ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__requester_wait_time_sla_breaches %}
Number of requester_wait_time SLA breaches on this ticket. Should be no more than 1.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__requester_wait_time_sla_instances %}
Number of requester_wait_time SLA instances on this ticket. Should be no more than 1.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__requester_wait_time_sla_name %}
Name of the SLA measuring requester_wait_time on this ticket
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__requester_wait_time_sla_target_in_minutes %}
Target of the requester_wait_time SLA in minutes
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__resolution_time_business_seconds %}
Number of business minutes (excludes weekends) used to fulfill the resolution_time SLA on this ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__resolution_time_calendar_seconds %}
Number of calendar minutes (includes weekends) used to fulfill the resolution_time SLA on this ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__resolution_time_sla_breaches %}
Number of resolution_time SLA breaches on this ticket. Should be no more than 1.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__resolution_time_sla_instances %}
Number of resolution_time SLA instances on this ticket. Should be no more than 1.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__resolution_time_sla_name %}
Name of the SLA measuring resolution_time on this ticket
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__resolution_time_sla_target_in_minutes %}
Target of the resolution_time SLA in minutes
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__agent_work_time_breached_at %}
Time that the agent_work_time SLA breached at
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__first_reply_time_breached_at %}
Time that the first_reply_time SLA breached at
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__next_reply_time_breached_at %}
Time that the next_reply_time SLA first breached at
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__periodic_update_time_breached_at %}
Time that the periodic_update_time SLA first breached at
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__requester_wait_time_breached_at %}
Time that the requester_wait_time SLA breached at
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__resolution_time_breached_at %}
Time that the resolution_time SLA breached at
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__reply_time_metric_instances %}
Number of times a reply time metric was triggered. This combines next reply time and first reply time.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__total_reply_time_business_seconds %}
Total number of business seconds used to fulfill any reply time instances on the ticket, combines first reply time and next reply time.
Excludes weekends
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__total_reply_time_calendar_seconds %}
Total number of calendar seconds used to fulfill any reply time instances on the ticket, combines first reply time and next reply time.
Includes weekends
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__processing_time_calendar_seconds %}
Standardised from the two processing time metrics; takes requester wait time if it has an SLA target, otherwise takes agent work time.
If neither has a target it takes requester wait time.
Total number of calendar seconds used to fulfill the metric, including weekends
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__processing_time_business_seconds %}
Standardised from the two processing time metrics; takes requester wait time if it has an SLA target, otherwise takes agent work time.
If neither has a target it takes requester wait time.
Total number of calendar seconds used to fulfill the metric, excluding weekends
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__is_processing_time_sla_breached %}
Standardised from the two processing time metrics; takes requester wait time if it has an SLA target, otherwise takes agent work time.
If neither has a target it takes requester wait time.
Boolean to indicate if the processing time SLA breached. Null if no SLA applied
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__is_processing_time_sla_target_in_business_hours %}
Standardised from the two processing time metrics; takes requester wait time if it has an SLA target, otherwise takes agent work time.
If neither has a target it takes requester wait time.
Boolean to indicate if the processing time SLA is business hours (excluding weekends). Null if no SLA applied
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__processing_time_sla_target_in_minutes %}
Standardised from the two processing time metrics; takes requester wait time if it has an SLA target, otherwise takes agent work time.
If neither has a target it takes requester wait time.
Target number of minutes for the processing time SLA.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__processing_time_sla_name %}
Standardised from the two processing time metrics; takes requester wait time if it has an SLA target, otherwise takes agent work time.
If neither has a target it takes requester wait time.
Name of the processing time SLA. Contains the actual metric in brackets at the end
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_metrics__processing_time_top_metric %}
Standardised from the two processing time metrics; takes requester wait time if it has an SLA target, otherwise takes agent work time.
If neither has a target it takes requester wait time.
Whether the processing time SLA is requester_wait_time or agent_work_time
{% enddocs %}
