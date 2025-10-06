# stg_sentry__project_error_event

{% docs stg_sentry__project_error_event__project_id %}
Unique identifier for the Sentry project associated with the error event. This ID links the event to a specific project in Sentry.
{% enddocs %}

{% docs stg_sentry__project_error_event__group_id %}
The identifier for the error group in Sentry. This ID groups related error events together, typically representing the same underlying issue or bug.
{% enddocs %}

{% docs stg_sentry__project_error_event__project_error_event_id %}
The unique identifier for the error event itself. This field is used to track and reference individual occurrences of errors within a project.
{% enddocs %}

{% docs stg_sentry__project_error_event__project_error_event_title %}
The title or description associated with the error event. This field provides a brief summary or context for the error.
{% enddocs %}

{% docs stg_sentry__project_error_event__project_error_event_location %}
The location (e.g., file, URL, or method) where the error occurred. This field helps pinpoint the source of the issue within the project.
{% enddocs %}

{% docs stg_sentry__project_error_event__project_error_event_platform %}
The platform or environment in which the error event occurred (e.g., web, mobile, or server). This field helps categorize the error by its runtime context.
{% enddocs %}

{% docs stg_sentry__project_error_event__project_error_event_message %}
A detailed message associated with the error event. This field contains the stack trace or other specific details about the error.
{% enddocs %}

{% docs stg_sentry__project_error_event__project_error_event_ip_address %}
The IP address from which the error event was reported. This field provides information about the origin of the error based on the user’s IP address.
{% enddocs %}

{% docs stg_sentry__project_error_event__project_error_event_culprit %}
The identifier for the piece of code or system component that caused the error. This could be a specific method, file, or service responsible for the failure.
{% enddocs %}

{% docs stg_sentry__project_error_event___fivetran_deleted %}
A boolean indicator (TRUE/FALSE) that specifies whether the record has been deleted in the source system. This field is managed by Fivetran to track deletions.
{% enddocs %}

{% docs stg_sentry__project_error_event__created_at %}
The date and time when the error event was created. This timestamp helps determine when the error occurred and how long it has been active.
{% enddocs %}

{% docs stg_sentry__project_error_event___fivetran_synced %}
A timestamp indicating the last time this record was successfully synced by Fivetran. This is used to track the currency of the data.
{% enddocs %}

{% docs stg_sentry__project_error_event__project_error_event_user_data %}
Additional user-related data associated with the error event. This can include user identifiers or relevant session information to help diagnose the issue.
{% enddocs %}
