# int_integration_sync_activities

{% docs int_integration_sync_activities__is_active %}
Flag whether the integration is active in a given month.  
For ATS integrations 3-month rolling activity is applied. For other integrations, monthly activity is applied.
{% enddocs %}

{% docs int_integration_sync_activities__deleted_month %}
The month when integration was deleted.
{% enddocs %}

{% docs int_integration_sync_activities__monthly_first_sync_date %}
Date when the integration was first synced in a given month.
{% enddocs %}

{% docs int_integration_sync_activities__is_sync_based_integration %}
Indicates whether the integration requires ongoing syncs (e.g. HRIS, ATS, Accounting).
{% enddocs %}

