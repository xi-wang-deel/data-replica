
# stg_deel_integrations__events

{% docs stg_deel_integrations__events__event_id %}
The unique ID for the integration event. The event can be related to integration sync or plugin, currently only for syncs.
{% enddocs %}

{% docs stg_deel_integrations__events__integration_id %}
The ID of the integration.
{% enddocs %}

{% docs stg_deel_integrations__events__resource_id %}
The ID of resource that is synced against the integration.
{% enddocs %}

{% docs stg_deel_integrations__events__raw_external_employee_id %}
The raw employee reference ID for the sync.
{% enddocs %}

{% docs stg_deel_integrations__events__external_employee_id %}
The external employee ID for the sync.
Created as a surrogate key using integration_id and employee_reference_id from the source data.
{% enddocs %}

{% docs stg_deel_integrations__events__legal_entity_id %}
Legal entity ID associated with the sync.
{% enddocs %}

{% docs stg_deel_integrations__events__event_type %}
The type of the event.
{% enddocs %}

{% docs stg_deel_integrations__events__event_status %}
The status of the event.
{% enddocs %}

{% docs stg_deel_integrations__events__event_category %}
The category of the event, currently `sync` only.
{% enddocs %}

{% docs stg_deel_integrations__events__accounting_plugin %}
The accounting integration plugin associated with the sync.
{% enddocs %}

{% docs stg_deel_integrations__events__error_message %}
The error message if the sync results in an error.
{% enddocs %}

{% docs stg_deel_integrations__events__is_synced %}
True if the sync is successful.
{% enddocs %}

{% docs stg_deel_integrations__events__is_error %}
True if the sync is error.
{% enddocs %}

{% docs stg_deel_integrations__events__is_gp_resource %}
True if sync is associated with GP (global payroll).
{% enddocs %}

{% docs stg_deel_integrations__events__is_invoice %}
True if sync is associated with invoice.
{% enddocs %}

{% docs stg_deel_integrations__events__is_gl %}
True if sync is associated with GL (General Ledger).  
General Ledger is a complete record of all the financial transactions of a business, organized by accounts. Deel allows clients to set up a GL from an approved payroll.
{% enddocs %}
