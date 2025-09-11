# int_zendesk_support_deel__slas

## IDs

{% docs int_zendesk_support_deel__slas__event_history_unique_id %}
Unique identifier for Event History Unique (VARCHAR)
{% enddocs %}

{% docs int_zendesk_support_deel__slas__sla_breach_assignee_id %}
Unique ID of the ZD user who was assigned to the ticket at the time the SLA was breached
{% enddocs %}

{% docs int_zendesk_support_deel__slas__metric_fulfilled_assignee_id %}
Unique ID of the ZD user who was assigned to the ticket at the time the SLA was fulfilled
{% enddocs %}

## Strings

{% docs int_zendesk_support_deel__slas__sla_breach_assignee_name %}
Name of the ZD user who was assigned to the ticket at the time the SLA was breached
{% enddocs %}

{% docs int_zendesk_support_deel__slas__metric_fulfilled_assignee_name %}
Name of the ZD user who was assigned to the ticket at the time the SLA was fulfilled
{% enddocs %}

{% docs int_zendesk_support_deel__slas__metric_source %}
Source of the metric calculation. Options are; manual, sla_policy.
{% enddocs %}

{% docs int_zendesk_support_deel__slas__sla_source %}
If there is an SLA target applied, then this is the source of this SLA. Options are; manual, sla_policy.
{% enddocs %}

{% docs int_zendesk_support_deel__slas__metric_granularity %}
Whether this metric is measured on a 'ticket' or 'support_case' level
{% enddocs %}

{% docs int_zendesk_support_deel__slas__sla_category %}
Category of the SLA. This groups together different processing times (requester wait and agent work) and reply times.
{% enddocs %}

## Numerics

{% docs int_zendesk_support_deel__slas__current_sla_target_in_minutes %}
Description for Current Sla Target In Minutes (VARCHAR)
{% enddocs %}

{% docs int_zendesk_support_deel__slas__calendar_seconds_used_to_fulfill_sla %}
Number of calendar seconds used to fulfill the SLA. For FRT and NRT this is the number of seconds between SLA activated and SLA fulfilled.
For other metrics, its the calendar_minutes_used_to_fulfill_sla * 60
{% enddocs %}

{% docs int_zendesk_support_deel__slas__business_seconds_used_to_fulfill_sla %}
Number of business seconds used to fulfill the SLA. For FRT and NRT this is the number of seconds (excluding weekends) between SLA activated and SLA fulfilled.
For other metrics, its the business_minutes_used_to_fulfill_sla * 60
{% enddocs %}

## Booleans

{% docs int_zendesk_support_deel__slas__is_sla_breached %}
Boolean to indicate if the SLA on the metric was breached.
{% enddocs %}

{% docs int_zendesk_support_deel__slas__is_current_sla_breached %}
Description for Is Current Sla Breached (VARCHAR)
{% enddocs %}

{% docs int_zendesk_support_deel__slas__is_metric_fulfilled %}
Boolean to indicate if the metric was fulfilled.
{% enddocs %}

{% docs int_zendesk_support_deel__slas__has_sla_target %}
Boolean to indicate if the metric has an SLA target applied. This can be from a manual calculation or from an SLA policy.
{% enddocs %}

{% docs int_zendesk_support_deel__slas__is_target_in_business_hours %}
Description for Is Target In Business Hours (VARCHAR)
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
'SLA 2.0 with Priority L2/3 (L2 & Country L2 Emails)',
'SLA 2.0 with Priority L1 (Core, Client and Country L1 Emails)'
And the following metrics:
- first_reply_time
- next_reply_time
- resolution_time
- requester_wait_time
{% enddocs %}

## Timestamps

{% docs int_zendesk_support_deel__slas__current_sla_breached_at %}
Description for Current Sla Breached At (TIMESTAMP)
{% enddocs %}

