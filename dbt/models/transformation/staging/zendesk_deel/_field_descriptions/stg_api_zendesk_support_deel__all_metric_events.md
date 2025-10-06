# stg_api_zendesk_support_deel__all_metric_events

## IDs

{% docs stg_api_zendesk_support_deel__all_metric_events__metric_event_id %}
Automatically assigned when the record is created
{% enddocs %}

{% docs stg_api_zendesk_support_deel__all_metric_events__ticket_id %}
Unique identifier for Ticket
{% enddocs %}

{% docs stg_api_zendesk_support_deel__all_metric_events__instance_id %}
The instance of the metric associated with the event.
{% enddocs %}

## Strings

{% docs stg_api_zendesk_support_deel__all_metric_events__metric %}
Indicates the type of service metric event being tracked in Zendesk Support.  
Each metric captures a different aspect of ticket handling time.  

**Possible values:**  
- **reply_time** → Time between ticket creation and the public agent reply.  
- **periodic_update_time** → Time between the last customer update and the next public agent comment.  
- **pausable_update_time** → Measures the same as `periodic_update_time`, but this metric is paused when the ticket is set to "Pending."  
- **agent_work_time** → Cumulative time an assigned agent spends working on a ticket.  
- **requester_wait_time** → Total time the requester (end-user) waits for a reply while the ticket is in an open status.  
- **group_ownership_time** → Total time a ticket remains assigned to a group before being reassigned or resolved.  
- **resolution_time** → Time from ticket creation to when the ticket is solved.  

{% enddocs %}

{% docs stg_api_zendesk_support_deel__all_metric_events__event_type %}
The type of the metric event. See Ticket metric event types reference. Allowed values are "activate", "pause", "fulfill", "apply_sla", "breach", "update_status", or "measure".
{% enddocs %}

## Numerics

{% docs stg_api_zendesk_support_deel__all_metric_events__metric_instance_event_order_desc %}
Metric Instance numerical event order
{% enddocs %}

## Booleans

{% docs stg_api_zendesk_support_deel__all_metric_events__is_deleted %}
True if event for Is Deleted
{% enddocs %}

## Timestamps

{% docs stg_api_zendesk_support_deel__all_metric_events__event_at %}
The time the event occurred
{% enddocs %}

{% docs stg_api_zendesk_support_deel__all_metric_events__next_event_at %}
The time the following event occurred
{% enddocs %}

## Semi-structured data

{% docs stg_api_zendesk_support_deel__all_metric_events__status %}
Available if type is "update_status". Minutes since the metric has been open.
{% enddocs %}

{% docs stg_api_zendesk_support_deel__all_metric_events__sla %}
Available if type is "apply_sla". The SLA policy and target being enforced on the ticket and metric in question, if any.
{% enddocs %}

