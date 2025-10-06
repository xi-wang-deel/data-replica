# stg_sentry__project_error_event_tag

{% docs stg_sentry__project_error_event_tag__pk %}
Surrogate PK to link tags to specific error events.
{% enddocs %}

{% docs stg_sentry__project_error_event_tag__project_error_event_id %}
Unique identifier for the error event in the Sentry project. This ID is used to link tags to specific error events.
{% enddocs %}

{% docs stg_sentry__project_error_event_tag__project_error_event_value %}
The value associated with the error tag. This field helps categorize or describe specific details about the error event, such as a specific error message or code.
{% enddocs %}

{% docs stg_sentry__project_error_event_tag__project_error_event_key %}
The key associated with the error tag. This field typically represents the type of error or the specific aspect of the event being tagged (e.g., environment, region, or type of failure).
{% enddocs %}

{% docs stg_sentry__project_error_event_tag__project_error_event_query %}
A query or filter that was used to retrieve or categorize the error event. This field provides context for how the error event was filtered or searched for.
{% enddocs %}

{% docs stg_sentry__project_error_event_tag___fivetran_deleted %}
A boolean indicator (TRUE/FALSE) that specifies whether the record has been deleted in the source system. This field is managed by Fivetran to track deletions.
{% enddocs %}

{% docs stg_sentry__project_error_event_tag___fivetran_synced %}
A timestamp indicating the last time this record was successfully synced by Fivetran. This is used to track the currency of the data.
{% enddocs %}
