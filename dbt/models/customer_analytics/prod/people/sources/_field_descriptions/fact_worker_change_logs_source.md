# fact_worker_change_logs_source

{% docs fact_worker_change_logs_source__unique_key %}
Unique surrogate key generated from concatenating worker_profile_id, organization_id, category, field_name, old_value, new_value, and changed_at
{% enddocs %}

{% docs fact_worker_change_logs_source__worker_profile_id %}
Unique identifier for the worker profile
{% enddocs %}

{% docs fact_worker_change_logs_source__organization_id %}
Unique identifier for the organization
{% enddocs %}

{% docs fact_worker_change_logs_source__category %}
Category of the change (org structure, worker relation, employment, address, custom field, or key field)
{% enddocs %}

{% docs fact_worker_change_logs_source__field_name %}
Name of the field that was changed
{% enddocs %}

{% docs fact_worker_change_logs_source__old_value %}
Previous value before the change
{% enddocs %}

{% docs fact_worker_change_logs_source__new_value %}
New value after the change
{% enddocs %}

{% docs fact_worker_change_logs_source__changed_at %}
Timestamp when the change occurred
{% enddocs %}

{% docs fact_worker_change_logs_source__month %}
Month of the change (truncated from changed_at)
{% enddocs %}