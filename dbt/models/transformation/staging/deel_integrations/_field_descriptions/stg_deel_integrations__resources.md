# stg_deel_integrations__resources

{% docs stg_deel_integrations__resources__resource_id %}
Number ID of the integration resource.
{% enddocs %}

{% docs stg_deel_integrations__resources__resource_uuid %}
UUID of the integration sync attempt.
{% enddocs %}

{% docs stg_deel_integrations__resources__resource_type %}
The type of resource was synced. Can one one of:
- `notification`
- `scheduled_notification`
- `person`
- `sync`
- `ticket`
{% enddocs %}

{% docs stg_deel_integrations__resources__resource_status %}
The status of the resource. Can one one of:
- `notification_sent`
- `scheduled_notification_created`
- `scheduled_notification_sent`
- `people_match_unmatched`
- `sync_complete`
- `ticket_created`
{% enddocs %}

{% docs stg_deel_integrations__resources__data_json %}
Raw data of the resource used to the sync.
{% enddocs %}

{% docs stg_deel_integrations__resources__reference_id %}
The external ID associated with the sync attempt, reference to other entitites in Deel e.g. invoice, payslip etc.
{% enddocs %}