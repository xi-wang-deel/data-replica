# stg_deel_integrations__integrations_base

{% docs stg_deel_integrations__integrations_base %}
Data Owner: Kadir Senkaya, Connectivity & Fintech  

Slack Channel ID: C05BE04PLTF  

Dev Owner: Integrations  

This table returns one row for each integration created by organization_id.  

Integrations lifecycle is the following:
- created: when user clicks connect, indicates integration_id was created
- connected: when the setup of the integration was completed
- activated: when a resource was synced successfully (a plugin/module/notification was enabled)
- deleted: when integration was deleted/disconnected
{% enddocs %}


{% docs stg_deel_integrations__integrations_base__integration_base_id %}
The unique ID of the table.
{% enddocs %}

{% docs stg_deel_integrations__integrations_base__integration_built_by %}
Who built the integration. Can be `deel` or `partner`.
{% enddocs %}

{% docs stg_deel_integrations__integrations_base__is_activated %}
Flag whether the integration is activated.
{% enddocs %}

{% docs stg_deel_integrations__integrations_base__integration_connected_at %}
Timestamp when the integration was connected.
{% enddocs %}

{% docs stg_deel_integrations__integrations_base__integration_managed_by %}
The team associated with the integration. Can be one of `api`, `connectors`, `strategic integrations`.
{% enddocs %}

{% docs stg_deel_integrations__integrations_base__build_method%}
The build method indicating the infrastructure used to build the integration.
- `connectors`: using connectors infra
- `direct`: the partner's public API
- `partner based`: the partner using Deel API
{% enddocs %}