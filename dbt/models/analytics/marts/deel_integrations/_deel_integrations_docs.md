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
**Model description**: This table returns sync events of Accounting and HRIS integrations. One row per sync event.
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

# fact_gp_integrations_sync_attempts

{% docs fact_gp_integrations_sync_attempts %}
**Data Owner**: Kadir Senkaya, Connectivity & Fintech  
**Slack Channel ID**: C05BE04PLTF  
**Dev Owner**: Integrations  
**Model description**: This table returns sync attempts of integrations that sync GP resources such as employee, expense or time off. One row per sync attempt.
{% enddocs %}

{% docs fact_gp_integrations_sync_attempts__number_of_legal_entity_ids %}
The number of legal entity IDs associated with the integration.
{% enddocs %}

{% docs fact_gp_integrations_sync_attempts__day_diff_from_created_to_activated %}
Day difference between integration created and activated dates.
{% enddocs %}

{% docs fact_gp_integrations_sync_attempts__day_diff_from_connected_to_activated %}
Day difference between integration connected and activated dates.
{% enddocs %}

{% docs fact_gp_integrations_sync_attempts__rn %}
Row number to filter by.
{% enddocs %}

# tmp_fact_integrations

{% docs tmp_fact_integrations %}
**Data Owner**: Kadir Senkaya, Connectivity & Fintech  
**Slack Channel ID**: C05BE04PLTF  
**Dev Owner**: Integrations  
**Model description**: This table returns integrations including both Deel-built and partner-built. One row per integration.  
_tmp in the naming indicates temporary. Once the old model is deprecated, and downstream models will be updated by this model, the model will be renamed.
{% enddocs %}

{% docs tmp_fact_integrations__number_of_gp_legal_entity_ids %}
The number of legal entity IDs associated with the GP synced integrations.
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
