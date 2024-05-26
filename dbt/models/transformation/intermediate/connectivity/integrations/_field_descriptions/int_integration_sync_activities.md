# int_integration_sync_activities

{% docs int_integration_sync_activities %}
**Data Owner:** Kadir Senkaya, Connectivity & Fintech  
**Slack Channel ID:** C05BE04PLTF  
**DEV Owner:** Integrations  
**Model description:** This table returns active months of integrations requiring ongoing syncs, such as Accounting, HRIS or ATS integrations. One row per integration per month.  
Activity means a successful sync in a month.
Active months start from when the integration was first activated until it is deleted or the current month.
{% enddocs %}

{% docs int_integration_sync_activities__is_active %}
Flag whether the integration is active in a given month.  
For ATS integrations 3-month rolling activity is applied. For other integrations, monthly activity is applied.
{% enddocs %}

{% docs int_integration_sync_activities__deleted_month %}
The month when integration was deleted.
{% enddocs %}
