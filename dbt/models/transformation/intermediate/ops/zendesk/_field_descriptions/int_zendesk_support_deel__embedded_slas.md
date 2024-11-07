# int_zendesk_support_deel__embedded_slas

{% docs int_zendesk_support_deel__embedded_slas__business_minutes_used_to_fulfill_sla %}
Total business minutes used to fulfill the SLA. This is pulled from the SLA policy calculation and excludes any time spent as paused.
{% enddocs %}

{% docs int_zendesk_support_deel__embedded_slas__calendar_minutes_used_to_fulfill_sla %}
Total calendar minutes used to fulfill the SLA. This is pulled from the SLA policy calculation and excludes any time spent as paused.
{% enddocs %}

{% docs int_zendesk_support_deel__embedded_slas__is_sla_policy_applied %}
Boolean to indicate if the metric has an SLA policy applied on this ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__embedded_slas__metric_duration_minutes %}
Number of minutes between the metric was activated until it was fulfilled for the last time.
{% enddocs %}

{% docs int_zendesk_support_deel__embedded_slas__metric_duration_seconds %}
Number of seconds between the metric was activated until it was fulfilled for the last time.
{% enddocs %}

{% docs int_zendesk_support_deel__embedded_slas__metric_duration_business_seconds %}
Number of business seconds between the metric was activated until it was fulfilled for the last time.
{% enddocs %}

{% docs int_zendesk_support_deel__embedded_slas__paused_minutes %}
Total number of calendar minutes spent in paused
{% enddocs %}

{% docs int_zendesk_support_deel__embedded_slas__sla_name %}
Name of the SLA policy applied on this metric on this ticket
{% enddocs %}

{% docs int_zendesk_support_deel__embedded_slas__sla_policy_id %}
Unique ID of the SLA policy applied on this metric on this ticket
{% enddocs %}

{% docs int_zendesk_support_deel__embedded_slas__sla_target_in_minutes %}
Number of minutes set as the target for this metric by the SLA policy
{% enddocs %}

{% docs int_zendesk_support_deel__embedded_slas__times_breached %}
Number of times this metric, on this instance, was breached for the ticket. In most cases this is just once per instance.
{% enddocs %}

{% docs int_zendesk_support_deel__embedded_slas__times_fulfilled %}
Number of times this metric, on this instance, was fulfilled. This can happen when metrics are paused then fulfilled again.
{% enddocs %}

{% docs int_zendesk_support_deel__embedded_slas__times_paused %}
Number of times this metric, on this instance, was paused. Metrics are paused when they enter certain statuses
{% enddocs %}

{% docs int_zendesk_support_deel__embedded_slas__unique_key %}
Unique key of the ke; formed from ticket_id, metric, instance_id
{% enddocs %}

{% docs int_zendesk_support_deel__embedded_slas__metric_activated_at %}
Timestamp when the metric was first activated on this instance on this ticket
eg.
FRT - when the ticket was created
RT - when the enduser sent a message
TRT - when the ticket was created
TPT - when the ticket was created
{% enddocs %}

{% docs int_zendesk_support_deel__embedded_slas__metric_last_fulfilled_at %}
Timestamp when the metric was last fulfilled for this instance on this ticket.
eg.
FRT - agent sends public reply
RT - agent sends public reply
TRT - ticket is solved
TPT - ticket is solved
{% enddocs %}

{% docs int_zendesk_support_deel__embedded_slas__sla_breached_at %}
Timestamp was the ticket was first breached on this instance on this ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__embedded_slas__sla_target_at %}
Timestamp when the SLA should be fulfilled by. Metric activated time + SLA target minutes.
{% enddocs %}

{% docs int_zendesk_support_deel__embedded_slas__is_metric_timer_still_counting %}
Boolean to indicate if the metric is still counting ie. it is currently unfulfilled. Metrics can be fulfilled (moved to solved) but then unfulfilled (moved to open again), so this boolean indicates the current status.
{% enddocs %}

{% docs int_zendesk_support_deel__embedded_slas__is_target_in_business_hours %}
Boolean to indicate if the SLA target is in business hours. Null if there's no SLA policy applied.
{% enddocs %}
