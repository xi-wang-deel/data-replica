#  stg_deel_accounting__resources

{% docs stg_deel_accounting__resources %}
**Data Owner:** Kadir Senkaya, Connectivity & Fintech  
**Slack Channel ID:** C05BE04PLTF  
**DEV Owner:** Integrations  
**Model description:** This table returns resource sync attempts against integrations. One row for each resource.
{% enddocs %}

{% docs stg_deel_accounting__resources__invoice_id %}
The ID of the invoice associated with the resource synced.
{% enddocs %}

{% docs stg_deel_accounting__resources__resource_type %}
The type of resource associated with sync attempt. e.g. `bill`, `bill_payment`, `invoice_pdf` and more.
{% enddocs %}

{% docs stg_deel_accounting__resources__plugin %}
The plugin or module associated with the resource synced. Can be one of: `document_sync`, `invoice_sync`, `payment_sync`, `vendor_management`.
{% enddocs %}

{% docs stg_deel_accounting__resources__resource_status %}
The status of the sync attempt.  
Can be one of: `dismissed`, `error`, `failed`, `ignored`, `pending`, `succeeded`.
{% enddocs %}

{% docs stg_deel_accounting__resources__is_synced %}
Flag whether the resource was synced.
{% enddocs %}

{% docs stg_deel_accounting__resources__is_invoice_synced %}
Flag whether the invoice was synced.
{% enddocs %}

{% docs stg_deel_accounting__resources__is_error %}
Flag whether the sync attempt failed with an error.  
Note that sync failures might occur without an error, if certain configurations (like email or employee name) aren't set by the client.
{% enddocs %}
