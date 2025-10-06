# int_integration_sync_activities

{% docs int_integration_sync_activities__is_active %}
Flag whether the integration is active in a given month.  
Applies 3-month rolling syncs for ATS, invoice or journal entry logic for Accounting, and monthly syncs for others.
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

{% docs int_integration_sync_activities__is_hris_gp_synced %}
True if any GP-related HRIS resources were synced in a month.
{% enddocs %}

{% docs int_integration_sync_activities__is_hris_non_gp_synced %}
True if any non-GP HRIS resources were synced in a month.
{% enddocs %}