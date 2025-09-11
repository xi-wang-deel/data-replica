# int_zendesk_support_deel__calls_metrics

## Strings

{% docs int_zendesk_support_deel__calls_metrics__previous_call_completion_status %}
The completion status of the previous call associated with the same ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__calls_metrics__call_category_type %}
A categorical description of the call based on its rank and the completion status of the previous call on the same ticket.
{% enddocs %}

## Numerics

{% docs int_zendesk_support_deel__calls_metrics__call_rank %}
The rank of the call based on the `created_at` timestamp within the same `ticket_id`, ordered from earliest to latest.
{% enddocs %}
