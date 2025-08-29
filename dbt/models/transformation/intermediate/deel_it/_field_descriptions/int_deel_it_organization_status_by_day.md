# int_deel_it_organization_status_by_day

{% docs int_deel_it_organization_status_by_day__unique_key %}
Unique identifier generated from the combination of date_day and organization_id. This serves as the primary key for the table.
{% enddocs %}

{% docs int_deel_it_organization_status_by_day__date_day %}
The specific date for which the organization status snapshot is valid.
{% enddocs %}

{% docs int_deel_it_organization_status_by_day__organization_id %}
The Hofy platform organization ID for this record.
{% enddocs %}

{% docs int_deel_it_organization_status_by_day__status %}
The final status for the organization on this date, either the last status of the day or the prior non-null status if no status was recorded today.
{% enddocs %}
