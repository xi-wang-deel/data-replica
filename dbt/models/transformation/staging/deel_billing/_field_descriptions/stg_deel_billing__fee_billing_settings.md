# stg_deel_billing__fee_billing_settings

{% docs stg_deel_billing__fee_billing_settings__billing_setting_id %}
Primary key.
{% enddocs %}

{% docs stg_deel_billing__fee_billing_settings__invoice_recipient_legal_entity_public_id %}
Reference to public.LegalEntities(public id), legal entity that will be used in the Bill to section of the invoice, does not need to match with the legal entity that the services were performed for.
{% enddocs %}

{% docs stg_deel_billing__fee_billing_settings__legal_entity_public_id %}
Reference to public.LegalEntities(public id), legal entity for which the services were performed, can be used to identify the pricing to apply for the fees.
{% enddocs %}

{% docs stg_deel_billing__fee_billing_settings__contract_oid %}
Reference to contracts(oid), contract oid used to generate the invoice, it is optional as some fees might be charged for many contracts.
{% enddocs %}

{% docs stg_deel_billing__fee_billing_settings__billing_grouping_key %}
External unique identifier per scope indicating which fee billing inputs will be grouped in an invoice.
{% enddocs %}

{% docs stg_deel_billing__fee_billing_settings__team_public_id %}
Reference to public.Teams(public id), team that will be used to group the different invoices.
{% enddocs %}

{% docs stg_deel_billing__fee_billing_settings__invoice_currency %}
Currency that will be used to issue the invoice.
{% enddocs %}

{% docs stg_deel_billing__fee_billing_settings__scope %}
Name of settings scope.
{% enddocs %}

{% docs stg_deel_billing__fee_billing_settings__vat_percentage %}
VAT % to be used when billing invoices.
{% enddocs %}

{% docs stg_deel_billing__fee_billing_settings__created_at %}
Date when the record was created.
{% enddocs %}

{% docs stg_deel_billing__fee_billing_settings__updated_at %}
Date when the record was updated.
{% enddocs %}

{% docs stg_deel_billing__fee_billing_settings__billing_schedule %}
Billing schedule for when it should run.
{% enddocs %}
