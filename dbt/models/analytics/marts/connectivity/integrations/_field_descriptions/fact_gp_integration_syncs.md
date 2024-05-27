
# fact_gp_integration_syncs

{% docs fact_gp_integration_syncs %}
**Data Owner**: Kadir Senkaya, Connectivity & Fintech  
**Slack Channel ID**: C05BE04PLTF  
**Dev Owner**: Integrations  
**Model description**: This table returns GP integration sync events per day per external employee.  
It is designed to find GP sync errors of employees to report on outstanding (unresolved) errors over time.
{% enddocs %}

{% docs fact_gp_integration_syncs__is_outstanding %}
Flag whether the sync error was outstanding on a particular date.
{% enddocs %}

{% docs fact_gp_integration_syncs__is_now_outstanding %}
Flag whether the sync error is currently outstanding.
{% enddocs %}

{% docs fact_gp_integration_syncs__is_resolved %}
Flag whether the sync error has been resolved.
{% enddocs %}

{% docs fact_gp_integration_syncs__is_resolved_next_date %}
Flag whether the sync error has been resolved within the next day after a failure.
{% enddocs %}

{% docs fact_gp_integration_syncs__is_last_in_error_group %}
Flag whether the sync error is the last in its error group.
{% enddocs %}

{% docs fact_gp_integration_syncs__rank_error_group %}
The Nth number of error in an error group.
{% enddocs %}

{% docs fact_gp_integration_syncs__sync_group_first_failed_at %}
Timestamp when the first sync failed for the group sync failures.
Sync group refers to a group of consecutive failures.
{% enddocs %}

{% docs fact_gp_integration_syncs__resolved_at %}
Timestamp when the sync error group was resolved.
{% enddocs %}

{% docs fact_gp_integration_syncs__number_of_days_to_resolve %}
Number of days it took to resolve a group of sync error from the time it first occurred.
{% enddocs %}

{% docs fact_gp_integration_syncs__number_of_days_still_outstanding %}
Number of days since the sync error occurred and it has not been resolved yet.
{% enddocs %}
