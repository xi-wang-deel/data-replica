# stg_api_zendesk_support_deel__all_metric_events

{% docs api_zendesk_support_deel_all_metric_events__metric_event_id %}
Automatically assigned when the record is created
{% enddocs %}

{% docs api_zendesk_support_deel_all_metric_events__instance_id %}
The instance of the metric associated with the event.
{% enddocs %}

{% docs api_zendesk_support_deel_all_metric_events__event_type %}
The type of the metric event. See Ticket metric event types reference. Allowed values are "activate", "pause", "fulfill", "apply_sla", "breach", "update_status", or "measure".
{% enddocs %}

{% docs api_zendesk_support_deel_all_metric_events__event_at %}
The time the event occurred
{% enddocs %}

{% docs api_zendesk_support_deel_all_metric_events__deleted %}
Available if type is "breach". In general, you can ignore any breach event when deleted is true.
{% enddocs %}

{% docs api_zendesk_support_deel_all_metric_events__status %}
Available if type is "update_status". Minutes since the metric has been open.
{% enddocs %}

{% docs api_zendesk_support_deel_all_metric_events__sla %}
Available if type is "apply_sla". The SLA policy and target being enforced on the ticket and metric in question, if any.
{% enddocs %}

{% docs api_zendesk_support_deel_all_metric_events__next_event_at %}
The time that the following event occurred on this ticket, metric and instance
{% enddocs %}

{% docs api_zendesk_support_deel_all_metric_events__metric_instance_event_order_desc %}
Ordered descending within ticket, metric, instance, event_type
{% enddocs %}