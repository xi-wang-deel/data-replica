# fact_integrations

{% docs fact_integrations__is_gp_synced %}
Flag whether the integration is synced any GP item. Note that only hris integrations can sync GP items.
{% enddocs %}

{% docs fact_integrations__is_accounting_first_sync_within_first_week_since_connected %}
True if the first invoice or GL sync occurred within 1 week of integration connection.
{% enddocs %}

{% docs fact_integrations__is_accounting_first_sync_within_first_month_since_connected %}
True if the first invoice or GL sync occurred within 1 month of integration connection.
{% enddocs %}

{% docs fact_integrations__integration_details %}
Details of the integration in json, storing data for audit purposes.
{% enddocs %}

{% docs fact_integrations__count_of_enabled_gp_entities %}
Number of GP entities synced by the integration.
{% enddocs %}

{% docs fact_integrations__days_to_activation_from_first_invoice_due_date %}
Number of days from the organization's first invoice due date to when this integration was activated.
{% enddocs %}

{% docs fact_integrations__is_activated_within_30d_of_first_invoice_due_date %}
True if the integration was activated within 30 days of the organization's first invoice due date.
{% enddocs %}

{% docs fact_integrations__is_activated_within_90d_of_first_invoice_due_date %}
True if the integration was activated within 90 days of the organization's first invoice due date.
{% enddocs %}

{% docs fact_integrations__is_first_accounting_activation_for_org %}
True if this is the first accounting integration activated for the organization.
{% enddocs %}

{% docs fact_integrations__org_first_invoice_due_date %}
The organization's first invoice due date, used as a reference point for timing analysis.
{% enddocs %}
