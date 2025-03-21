# stg_deel_payments_admin__template_mappings

{% docs stg_deel_payments_admin__template_mappings__template_mapping_id %}
system public id - unique key
{% enddocs %}

{% docs stg_deel_payments_admin__template_mappings__legal_entity_id %}
id of legal entity for which template has been requested, references public.“LegalEntities”
{% enddocs %}

{% docs stg_deel_payments_admin__template_mappings__template_id %}
id of template created for this request, references bts.templates
{% enddocs %}

{% docs stg_deel_payments_admin__template_mappings__requester_profile_id %}
id of profile that has requested template, references public.profile
{% enddocs %}

{% docs stg_deel_payments_admin__template_mappings__provider %}
name of provider (bank or another PSP) for which template has been requested
{% enddocs %}

{% docs stg_deel_payments_admin__template_mappings__organization_id %}
Id of the related organization
{% enddocs %}

{% docs stg_deel_payments_admin__template_mappings__currency %}
currency code for which template has been requested
{% enddocs %}

{% docs stg_deel_payments_admin__template_mappings__status %}
current status of template mapping
{% enddocs %}

{% docs stg_deel_payments_admin__template_mappings__country %}
country code for which template has been requested
{% enddocs %}

{% docs stg_deel_payments_admin__template_mappings__rail %}
name of payment rail (SEPA, SWIFT, ACH, etc.) for which template has been requested
{% enddocs %}

{% docs stg_deel_payments_admin__template_mappings__created_at %}
template mapping creation time
{% enddocs %}

{% docs stg_deel_payments_admin__template_mappings__updated_at %}
template mapping update time
{% enddocs %}
