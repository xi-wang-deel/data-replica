# int_hubspot_form_submission_events

{% docs int_hubspot_form_submission_events_unique_key %}
Surrogate key for the form submission record.
{% enddocs %}

{% docs int_hubspot_form_submission_events_lead_source_detail_enriched %}
Combined lead source detail using lead_source_detail with fallback to lead_source_details_v2 when needed.
{% enddocs %}

{% docs int_hubspot_form_submission_events_event_action %}
The specific action associated with the form submission.
{% enddocs %}

{% docs int_hubspot_form_submission_events_event_category %}
The category of the action. It provides further details to action.
{% enddocs %}

{% docs int_hubspot_form_submission_events_event_override_attribute %}
The attribute that overrides the default score of the event. It is the event_engagement_level for in-person events and event_category for other events.
{% enddocs %}
