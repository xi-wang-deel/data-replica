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

{% docs int_lead_scoring_events__event_host%}
For physical events (tradeshows, hosted events, webinars), the host of the event (deel, partner)
{% enddocs %}

{% docs int_lead_scoring_events__event_asset%}
Standardised free text field with content depending on reason:
- Content Download → exact title (e.g. “payroll_compliance_guide_2025”)
- Interactive Tool → product/tool name (e.g. “global_hiring_calculator”)
- Event/Webinar/Tradeshow → official name (“unleash_americas_2025”)
{% enddocs %}


