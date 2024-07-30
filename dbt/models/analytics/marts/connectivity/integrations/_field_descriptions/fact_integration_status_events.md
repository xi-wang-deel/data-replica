# fact_integration_status_events

{% docs fact_integration_status_events__integration_status %}
Status of the integration.  
Can be one of `setting_up`, `ready`, `auth_required`, `auth_restored`, `auth_deleted`.
{% enddocs %}

{% docs fact_integration_status_events__event_rank %}
The order of the event for an integration.
{% enddocs %}

{% docs fact_integration_status_events__is_last_status %}
Indicates if this is the latest status.
{% enddocs %}

{% docs fact_integration_status_events__time_auth_required_to_restored_in_sec %}
Time in seconds from `auth_required` to `auth_restored`.
{% enddocs %}

{% docs fact_integration_status_events__time_auth_required_to_deleted_in_sec %}
Time in seconds from `auth_required` to `auth_deleted`.
{% enddocs %}

{% docs fact_integration_status_events__is_auth_required_now %}
Indicates if the current status is `auth_required`.
{% enddocs %}

{% docs fact_integration_status_events__time_still_in_auth_required_in_min %}
Time in minutes that the status has been `auth_required`.
{% enddocs %}