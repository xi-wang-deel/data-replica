# int_hubspot_marketing_events

{% docs int_hubspot_marketing_events_unique_key %}
Surrogate key based on hubspot_id | event_action | event_category | event_engagement_level | event_at
{% enddocs %}

{% docs int_hubspot_marketing_events_event_category %}
The category of the action. It provides further details to action.
{% enddocs %}

{% docs int_hubspot_marketing_events_event_action %}
The specific user action.
{% enddocs %}

{% docs int_hubspot_marketing_events_products_of_interest %}
Products identified from the products_of_interest field in form submissions or content-based product mappings.
If unavailable, defaults sequentially to keyword-level, ad-level, or campaign-level product mappings.
{% enddocs %}
