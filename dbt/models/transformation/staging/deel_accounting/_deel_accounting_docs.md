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

# stg_deel_accounting__vendors

{% docs stg_deel_accounting__vendors %}
**Data Owner:** Kadir Senkaya, Connectivity & Fintech  
**Slack Channel ID:** C05BE04PLTF  
**DEV Owner:** Integrations  
**Model description:** This table is DEPRECATED, returning vendors of Xero V1 integration.  
Each vendor represents an individual (contractor or employee) associated with an invoice. Vendors are matched to employees either by email or manually using the People Match plugin.
{% enddocs %}

{% docs stg_deel_accounting__vendors__vendor_id %}
ID of the vendor.
{% enddocs %}

{% docs stg_deel_accounting__vendors__provider_id %}
ID of the provider for the vendor.
{% enddocs %}

{% docs stg_deel_accounting__vendors__team_id %}
ID of the team, referencing `public.teams.id`. Teams are a collection of people in a company e.g. a department or smaller - a team within a department.
{% enddocs %}

{% docs stg_deel_accounting__vendors__vendor_name %}
Name of the vendor.
{% enddocs %}

{% docs stg_deel_accounting__vendors__currency %}
Currency being used on the vendor.
{% enddocs %}

{% docs stg_deel_accounting__vendors__data %}
Categories information assigned to the vendor.
{% enddocs %}