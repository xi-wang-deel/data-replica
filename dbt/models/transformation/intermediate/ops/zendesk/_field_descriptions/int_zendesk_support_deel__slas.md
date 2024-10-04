# int_zendesk_support_deel__slas

{% docs int_zendesk_support_deel__slas__sla_breach_assignee_name %}
Name of the ZD user who was assigned to the ticket at the time the SLA was breached
{% enddocs %}

{% docs int_zendesk_support_deel__slas__sla_breach_assignee_id %}
Unique ID of the ZD user who was assigned to the ticket at the time the SLA was breached
{% enddocs %}

{% docs int_zendesk_support_deel__slas__has_sla_target %}
Boolean to indicate if the metric has an SLA target applied. This can be from a manual calculation or from an SLA policy.
{% enddocs %}

{% docs int_zendesk_support_deel__slas__sla_source %}
If there is an SLA target applied, then this is the source of this SLA. Options are; manual, sla_policy.
{% enddocs %}

{% docs int_zendesk_support_deel__slas__metric_source %}
Source of the metric calculation. Options are; manual, sla_policy.
{% enddocs %}

{% docs int_zendesk_support_deel__slas__is_metric_fulfilled %}
Boolean to indicate if the metric was fulfilled.
{% enddocs %}

{% docs int_zendesk_support_deel__slas__is_sla_breached %}
Boolean to indicate if the SLA on the metric was breached.
{% enddocs %}

{% docs int_zendesk_support_deel__slas__is_core_sla_metric %}
Boolean to indicate if the SLA is one of our core KPIs. These are limited to the following SLA policies:
'L2 SLA',
'5 Days - Long Process SLA',
'Support SLA (Client & Country Chats)',
'Support SLA (Client & Country Emails)',
'Support SLA (Client & Country Emails) (For Internal Help)',
'Support SLA (Core Emails)',
'Support SLA (Core Emails) (For Internal Help)',
'Support SLA (Core chats)',
'Support L1 Reopenings'
And the following metrics:
- first_reply_time
- next_reply_time
- resolution_time
- requester_wait_time
{% enddocs %}
