# stg_sentry__issue_event_tag

{% docs stg_sentry__issue_event_tag__pk %}
Surrogate PK for the issue event associated with this tag. This links the tag to a specific issue event within Sentry.
{% enddocs %}

{% docs stg_sentry__issue_event_tag__issue_event_id %}
The unique identifier for the issue event associated with this tag. This links the tag to a specific issue event within Sentry.
{% enddocs %}

{% docs stg_sentry__issue_event_tag__issue_event_tag_key %}
The key or name of the tag. Tags are used to categorize or label issue events with specific attributes or metadata.
{% enddocs %}

{% docs stg_sentry__issue_event_tag__issue_event_tag_value %}
The value associated with the tag key. This provides additional detail or context for the tag, such as a specific environment, version, or user attribute.
{% enddocs %}

{% docs stg_sentry__issue_event_tag__issue_event_tag_query %}
A queryable representation of the tag, often used to filter or search for issue events based on specific tags. This field facilitates analysis and troubleshooting.
{% enddocs %}

{% docs stg_sentry__issue_event_tag___fivetran_deleted %}
A boolean indicator (TRUE/FALSE) that specifies whether the record has been deleted in the source system. This field is managed by Fivetran to track deletions.
{% enddocs %}

{% docs stg_sentry__issue_event_tag___fivetran_synced %}
A timestamp indicating the last time this record was successfully synced by Fivetran. This is used to track the currency of the data.
{% enddocs %}
