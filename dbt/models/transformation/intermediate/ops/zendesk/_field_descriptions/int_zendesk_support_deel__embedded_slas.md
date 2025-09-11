# int_zendesk_support_deel__embedded_slas

## IDs

{% docs int_zendesk_support_deel__embedded_slas__unique_key %}
A unique key combining the `ticket_id`, `instance_id`, and `metric` to form a unique identifier for each metric instance on a ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__embedded_slas__sla_policy_id %}
Unique ID of the SLA policy applied on this metric on this ticket
{% enddocs %}

## Strings

{% docs int_zendesk_support_deel__embedded_slas__sla_name %}
The name of the SLA policy applied to the ticket.
{% enddocs %}

## Numerics

{% docs int_zendesk_support_deel__embedded_slas__metric_duration_seconds %}
The total duration of the metric timer in seconds.
{% enddocs %}

{% docs int_zendesk_support_deel__embedded_slas__metric_duration_business_seconds %}
The total duration of the metric timer in business seconds.
{% enddocs %}

{% docs int_zendesk_support_deel__embedded_slas__metric_duration_minutes %}
The total duration of the metric timer in minutes.
{% enddocs %}

{% docs int_zendesk_support_deel__embedded_slas__sla_target_in_minutes %}
The target time for the SLA, in minutes.
{% enddocs %}

{% docs int_zendesk_support_deel__embedded_slas__current_sla_target_in_minutes %}
The target time for the current SLA, in minutes.
{% enddocs %}

{% docs int_zendesk_support_deel__embedded_slas__last_calendar_minutes_used_to_fulfill_sla %}
The number of calendar minutes used to fulfill the SLA the last time it was fulfilled.
{% enddocs %}

{% docs int_zendesk_support_deel__embedded_slas__last_business_minutes_used_to_fulfill_sla %}
The number of business minutes used to fulfill the SLA the last time it was fulfilled.
{% enddocs %}

{% docs int_zendesk_support_deel__embedded_slas__times_paused %}
The number of times the metric timer was paused.
{% enddocs %}

{% docs int_zendesk_support_deel__embedded_slas__times_fulfilled %}
The number of times the metric's SLA was fulfilled.
{% enddocs %}

{% docs int_zendesk_support_deel__embedded_slas__times_breached %}
The number of times the metric's SLA was breached.
{% enddocs %}

{% docs int_zendesk_support_deel__embedded_slas__paused_minutes %}
Total number of calendar minutes spent in paused
{% enddocs %}

## Booleans

{% docs int_zendesk_support_deel__embedded_slas__is_sla_policy_applied %}
Indicates whether an SLA policy was applied to this metric.
{% enddocs %}

{% docs int_zendesk_support_deel__embedded_slas__is_metric_timer_still_counting %}
Indicates if the SLA timer is still actively counting.
{% enddocs %}

{% docs int_zendesk_support_deel__embedded_slas__is_target_in_business_hours %}
Indicates whether the SLA target is measured in business hours.
{% enddocs %}

{% docs int_zendesk_support_deel__embedded_slas__is_sla_same_as_current %}
Indicates whether the SLA is the same as the current SLA.
{% enddocs %}

## Timestamps

{% docs int_zendesk_support_deel__embedded_slas__metric_activated_at %}
The timestamp when the metric timer was first activated.
{% enddocs %}

{% docs int_zendesk_support_deel__embedded_slas__metric_last_fulfilled_at %}
The timestamp when the metric's SLA was last fulfilled.
{% enddocs %}

{% docs int_zendesk_support_deel__embedded_slas__sla_target_at %}
The timestamp at which the SLA target is expected to be met.
{% enddocs %}

{% docs int_zendesk_support_deel__embedded_slas__current_sla_target_at %}
The timestamp at which the current SLA target is expected to be met.
{% enddocs %}

{% docs int_zendesk_support_deel__embedded_slas__sla_breached_at %}
Timestamp was the ticket was first breached on this instance on this ticket.
{% enddocs %}

