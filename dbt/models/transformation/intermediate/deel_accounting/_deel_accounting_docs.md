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

# int_xero_integration_sync_attempts

{% docs int_xero_integration_sync_attempts %}
**Data Owner**: Kadir Senkaya, Connectivity & Fintech  
**Slack Channel ID**: C05BE04PLTF  
**Dev Owner**: Integrations  
**Model description**: This table returns invoice sync attempts for Xero integration. Note that resources of other integrations have been migrated to `resources` table, except for Xero.
{% enddocs %}

# int_accounting_integrations_sync_attempts

{% docs int_accounting_integrations_sync_attempts %}
**Data Owner**: Kadir Senkaya, Connectivity & Fintech  
**Slack Channel ID**: C05BE04PLTF  
**Dev Owner**: Integrations  
**Model description**: This table returns all sync attempts for accounting integrations.  
Note that `sync_attempt_id` is not unique, due to joining two upstream sources having ID as increment number.
Consider counting on `pk` field when distinct count is needed.
{% enddocs %}