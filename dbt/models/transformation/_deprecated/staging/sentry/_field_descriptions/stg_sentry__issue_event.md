# stg_sentry__issue_event

{% docs stg_sentry__issue_event__project_id %}
Unique identifier for the Sentry project associated with the issue event. This field links the event to a specific project in Sentry.
{% enddocs %}

{% docs stg_sentry__issue_event__issue_event_id %}
Unique identifier for the issue within the Sentry project. This ID is used to track and reference specific issues.
{% enddocs %}

{% docs stg_sentry__issue_event__group_id %}
The identifier for the issue group. This groups related issues together, typically representing the same underlying bug or problem.
{% enddocs %}

{% docs stg_sentry__issue_event__issue_event_location %}
The location (e.g., file, method, or URL) where the issue occurred. This field helps to pinpoint the source of the problem within the project.
{% enddocs %}

{% docs stg_sentry__issue_event__issue_event_title %}
The title or brief description of the issue. This field provides a concise summary of the problem.
{% enddocs %}

{% docs stg_sentry__issue_event__issue_event_culprit %}
The specific piece of code or system component responsible for the issue. This could be a method, file, or service that caused the problem.
{% enddocs %}

{% docs stg_sentry__issue_event__issue_event_platform %}
The platform or environment in which the issue occurred (e.g., web, mobile, or server). This field provides context about the runtime environment of the issue.
{% enddocs %}

{% docs stg_sentry__issue_event__issue_event_ip_address %}
The IP address from which the issue was reported. This field helps to identify the origin of the issue or the user experiencing it.
{% enddocs %}

{% docs stg_sentry__issue_event__issue_event_message %}
A detailed message associated with the issue. This could include a stack trace or other error details to aid in debugging.
{% enddocs %}

{% docs stg_sentry__issue_event___fivetran_deleted %}
A boolean indicator (TRUE/FALSE) that specifies whether the record has been deleted in the source system. This field is managed by Fivetran to track deletions.
{% enddocs %}

{% docs stg_sentry__issue_event___fivetran_synced %}
A timestamp indicating the last time this record was successfully synced by Fivetran. This is used to track the currency of the data.
{% enddocs %}

{% docs stg_sentry__issue_event__created_at %}
The date and time when the issue event was created. This timestamp helps determine when the issue was first recorded.
{% enddocs %}

{% docs stg_sentry__issue_event__issue_event_user_data %}
Additional user-related data associated with the issue. This can include user identifiers or relevant session information to help diagnose the problem.
{% enddocs %}
