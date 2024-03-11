# int_accounting_integrations_events

{% docs int_accounting_integrations_events__is_integration_used %}
Flag whether an invoice was synced or auto-sync enabled for the integration.
{% enddocs %}

{% docs int_accounting_integrations_events__integration_activated_at %}
Timestamp when the integration was considered to be activated.
Activity or usage refers an integration with at least one invoice synced or auto-sync enabled.
{% enddocs %}

{% docs int_accounting_integrations_events__invoice_synced_at %}
Timestamp when an invoice was synced successfully.
{% enddocs %}

{% docs int_accounting_integrations_events__first_invoice_synced_at %}
Timestamp when the first invoice was synced by the integration.
{% enddocs %}

# int_xero_syncs

{% docs int_xero_syncs %}
**Data Owner**: Kadir Senkaya, Connectivity & Fintech  
**Slack Channel ID**: C05BE04PLTF  
**Dev Owner**: Integrations  
**Model description**: This table returns invoice sync events for Xero v1 integration. Note that sync events of other integrations have been migrated to `integration_transactions` table, except for Xero.
{% enddocs %}

# int_accounting_integration_syncs

{% docs int_accounting_integration_syncs %}
**Data Owner**: Kadir Senkaya, Connectivity & Fintech  
**Slack Channel ID**: C05BE04PLTF  
**Dev Owner**: Integrations  
**Model description**: This table returns syncs against accounting integrations. One row per sync event.
{% enddocs %}

{% docs int_accounting_integration_syncs__invoice_synced_at %}
Timestamp when the invoice was synced.
{% enddocs %}