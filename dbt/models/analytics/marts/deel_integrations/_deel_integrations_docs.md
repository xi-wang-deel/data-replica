# survey_submissions

{% docs application_survey_submissions__application_name %}
Lower case application name. The non-null application name in survey applications data is preferred over that found in survey submissions data.
{% enddocs %}

# fact_accounting_integrations_daily_activity

{% docs fact_accounting_integrations_daily_activity %}
**Data Owner**: Kadir Senkaya, Connectivity & Fintech
**Slack Channel ID**: C05BE04PLTF
**Dev Owner**: Integrations
**Model description**: This table returns active integrations per organization per day.  
Active refers that an integration synced an invoice once or has auto-sync enabled.  
Active days span from when the integration was first activated until it is deleted, or the current date.
{% enddocs %}

{% docs fact_accounting_integrations_daily_activity__is_synced_within_first_week_since_created %}
Flag whether integration was synced an invoice within first week since it was created.
{% enddocs %}

# fact_accounting_integrations_monthly_activity

{% docs fact_accounting_integrations_monthly_activity %}
**Data Owner**: Kadir Senkaya, Connectivity & Fintech
**Slack Channel ID**: C05BE04PLTF
**Dev Owner**: Integrations
**Model description**: This table returns active months of integrations per organization per month.  
Active refers that an integration synced an invoice in a given month or has auto-sync enabled. If no invoice synced in a given month, `is_active` will be false.  
Active months span from when the integration was first activated until it is deleted or the current month.  
{% enddocs %}

{% docs fact_accounting_integrations_monthly_activity__is_active %}
Flag whether the integration was active in a given month.  
Activity refers to the integration synced an invoice in a given month or has auto-sync enabled.
{% enddocs %}

{% docs fact_accounting_integrations_monthly_activity__is_first_active_month %}
Flag whether the month is the first active month for the integration.
{% enddocs %}


# fact_integration_syncs

{% docs fact_integration_syncs %}
**Data Owner**: Kadir Senkaya, Connectivity & Fintech  
**Slack Channel ID**: C05BE04PLTF  
**Dev Owner**: Integrations  
**Model description**: This table returns sync events of integrations. One row per sync event.
{% enddocs %}

{% docs fact_integration_syncs__sync_id %}
ID of the sync event.
{% enddocs %}

{% docs fact_integration_syncs__sync_status %}
Status of the sync. Can be `sync_completed` or `sync_failed`.
{% enddocs %}

{% docs fact_integration_syncs__sync_item %}
Item of the sync. e.g. `bill`, `payslip`, `time_off` etc.
{% enddocs %}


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


# tmp_fact_integrations

{% docs tmp_fact_integrations %}
**Data Owner**: Kadir Senkaya, Connectivity & Fintech  
**Slack Channel ID**: C05BE04PLTF  
**Dev Owner**: Integrations  
**Model description**: This table returns integrations including both Deel-built and partner-built. One row per integration.  
_tmp in the naming indicates temporary. Once the old model is deprecated, and downstream models will be updated by this model, the model will be renamed.
{% enddocs %}

{% docs tmp_fact_integrations__is_gp_synced %}
Flag whether the integration is synced any GP item. Note that only hris integrations can sync GP items.
{% enddocs %}

{% docs tmp_fact_integrations__is_invoice_synced_within_first_week_since_created %}
Flag whether integration was synced an invoice within first week since it was created.
{% enddocs %}

{% docs tmp_fact_integrations__integration_details %}
Details of the integration in json, storing data for audit purposes.
{% enddocs %}

# fact_integration_monthly_activity

{% docs fact_integration_monthly_activity %}
**Data Owner**: Kadir Senkaya, Connectivity & Fintech  
**Slack Channel ID**: C05BE04PLTF  
**Dev Owner**: Integrations  
**Model description**: This table returns active months of integrations, with one row per integration per month.  
For integrations syncing data, activity means a successful sync in a month. For integrations not syncing data, activity indicates the integration remains active (not deleted).  
Active months span from when the integration was first activated until it is deleted or the current month.
{% enddocs %}
