# base_zendesk_support_deel__slas

## IDs
{% docs base_zendesk_support_deel__slas__unique_key %}
Unique key of model, formed from ticket_id, instance_id, metric
{% enddocs %}

{% docs base_zendesk_support_deel__slas__ticket_id %}
Ticket ID from Zendesk
{% enddocs %}

{% docs base_zendesk_support_deel__slas__instance_id %}
Sequential ID of the SLA on a ticket eg. the first time a specific SLA is applied, instance_id is 1, then 2 etc
{% enddocs %}

## Strings
{% docs base_zendesk_support_deel__slas__metric %}
Metric that the SLA is measuring:
1.periodic_update_time  
2.resolution_time  
3.reply_time  
4.pausable_update_time  
5.agent_work_time  
6.requester_wait_time  
{% enddocs %}

{% docs base_zendesk_support_deel__slas__sla_name %}
Display name of the SLA
{% enddocs %}

## Numerics
{% docs base_zendesk_support_deel__slas__sla_target_in_minutes %}
Target number of minutes that should be used to fulfill the SLA
{% enddocs %}

{% docs base_zendesk_support_deel__slas__calendar_minutes_used_to_fullfill_sla %}
Number of minutes used to fulfill the SLA including non-working hours
{% enddocs %}

{% docs base_zendesk_support_deel__slas__business_minutes_used_to_fulfill_sla %}
Number of minutes used to fulfill the SLA excluding non-working hours
{% enddocs %}

## Booleans
*(none yet)*

## Dates
*(none yet)*

## Timestamps
{% docs base_zendesk_support_deel__slas__sla_applied_at %}
Timestamp when the SLA started
{% enddocs %}

{% docs base_zendesk_support_deel__slas__sla_fullfilled_at %}
Timestamp when the SLA was fulfilled
{% enddocs %}

{% docs base_zendesk_support_deel__slas__sla_breached_at %}
Timestamp when the SLA was breached
{% enddocs %}

{% docs base_zendesk_support_deel__slas__last_status_update_at %}
Last time the SLA status was updated.
{% enddocs %}

## Semi-structured data
*(none yet)*
