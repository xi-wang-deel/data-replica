
# fact_integrations

{% docs fact_integrations %}
**Data Owner**: Kadir Senkaya, Connectivity & Fintech  
**Slack Channel ID**: C05BE04PLTF  
**Dev Owner**: Integrations  
**Model description**: This table returns integrations including both Deel-built and partner-built, with one row per integration.
{% enddocs %}

{% docs fact_integrations__is_gp_synced %}
Flag whether the integration is synced any GP item. Note that only hris integrations can sync GP items.
{% enddocs %}

{% docs fact_integrations__is_invoice_synced_within_first_week_since_created %}
Flag whether integration was synced an invoice within first week since it was created.
{% enddocs %}

{% docs fact_integrations__integration_details %}
Details of the integration in json, storing data for audit purposes.
{% enddocs %}
