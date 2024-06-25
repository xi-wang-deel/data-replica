# fact_integration_syncs_daily

{% docs fact_integration_syncs_daily %}
**Data Owner**: Kadir Senkaya, Connectivity & Fintech  
**Slack Channel ID**: C05BE04PLTF  
**Dev Owner**: Integrations  
**Model description**: This table returns integration sync events per day, designed to track outstanding errors and resolution time.
{% enddocs %}

{% docs fact_integration_syncs_daily__is_outstanding %}
Flag whether the sync error was outstanding on a particular date.
{% enddocs %}

{% docs fact_integration_syncs_daily__is_now_outstanding %}
Flag whether the sync error is currently outstanding.
{% enddocs %}

{% docs fact_integration_syncs_daily__is_resolved %}
Flag whether the sync error has been resolved.
{% enddocs %}

{% docs fact_integration_syncs_daily__is_resolved_next_date %}
Flag whether the sync error has been resolved within the next day after a failure.
{% enddocs %}

{% docs fact_integration_syncs_daily__is_last_in_error_group %}
Flag whether the sync error is the last in its error group.
{% enddocs %}

{% docs fact_integration_syncs_daily__rank_error_group %}
The Nth number of error in an error group.
{% enddocs %}

{% docs fact_integration_syncs_daily__sync_group_first_failed_at %}
Timestamp when the first sync failed for the group sync failures.
Sync group refers to a group of consecutive failures.
{% enddocs %}

{% docs fact_integration_syncs_daily__resolved_at %}
Timestamp when the sync error group was resolved.
{% enddocs %}

{% docs fact_integration_syncs_daily__number_of_days_to_resolve %}
Number of days it took to resolve a group of sync error from the time it first occurred.
{% enddocs %}

{% docs fact_integration_syncs_daily__number_of_days_still_outstanding %}
Number of days since the sync error occurred and it has not been resolved yet.
{% enddocs %}

{% docs fact_integration_syncs_daily__integration_segment %}
Segment of the integration e.g. accounting or gp.
{% enddocs %}

{% docs fact_integration_syncs_daily__is_resolved_next_3d %}
Flag whether the sync error has been resolved within the next 3 days after a failure.
{% enddocs %}
