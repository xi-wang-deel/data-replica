# int_lead_scoring_events

{% docs int_lead_scoring_events__marketing_qualified_reason_group%}
The high level grouping of the reason for the marketing qualified lead (MQL) status.
{% enddocs %}

{% docs int_lead_scoring_events__event_lifecycle_status %}
The lifecycle status of the lead scoring event at the time of the event as:
- New Logo: if the account has no revenue or the last revenue date is more than 180 days ago
- Cross Sell: if the account has revenue in less than 180 days ago but the revenue product is different from the product of event.
- Expansion: if the account has revenue in less than 180 days ago and the revenue product is the same as the product of event.
- General: if the account has revenue in less than 180 days ago but the product of the event can't be determined.
{% enddocs %}
