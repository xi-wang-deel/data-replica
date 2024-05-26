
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
