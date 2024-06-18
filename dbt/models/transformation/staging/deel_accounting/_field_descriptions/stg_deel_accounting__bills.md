# stg_deel_accounting__bills

{% docs stg_deel_accounting__bills %}
**Data Owner:** Kadir Senkaya, Connectivity & Fintech  
**Slack Channel ID:** C05BE04PLTF  
**DEV Owner:** Integrations  
**Model description:** This table returns invoice sync attempts for some accounting integrations. Should be only used for `xero` integration.
{% enddocs %}

{% docs stg_deel_accounting__bills__is_error %}
Flag whether the sync attempt failed.
{% enddocs %}

{% docs stg_deel_accounting__bills__sync_resource_type %}
The type of resource associated with sync attempt e.g. `bill`
{% enddocs %}

{% docs stg_deel_accounting__bills__sync_attempt_status %}
The status of the sync attempt e.g. `sync_failed`, `sync_completed`, `sync_ignored`.
{% enddocs %}
