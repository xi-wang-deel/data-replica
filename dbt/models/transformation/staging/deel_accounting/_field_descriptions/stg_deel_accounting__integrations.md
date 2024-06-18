# stg_deel_accounting__integrations

{% docs stg_deel_accounting__integrations %}
**Data Owner:** Kadir Senkaya, Connectivity & Fintech  
**Slack Channel ID:** C05BE04PLTF  
**DEV Owner:** Integrations  
**Model description:** This table returns integrations with third-party accounting tools. One row for each integration.  
_tmp in the naming indicates temporary. Once the old models are deprecated, and downstream models will be updated by this model, the model will be renamed.
{% enddocs %}

{% docs stg_deel_accounting__integrations__integration_status %}
The status of the integration. Can be one of: 
- `ready`: setup is finished and integration is ready to use 
- `setting_up`: incomplete integration
- `auth_required`: when the connection is lost against the provider
- `failed`: deprecated
{% enddocs %}

{% docs stg_deel_accounting__integrations__is_auto_sync_enabled %}
Flag whether auto sync of invoices is enabled.
{% enddocs %}

{% docs stg_deel_accounting__integrations__integration_connected_at %}
Timestamp when the integration was set up and ready to use.
{% enddocs %}

{% docs stg_deel_accounting__integrations__data_json %}
Settings of the integration in JSON.
{% enddocs %}
