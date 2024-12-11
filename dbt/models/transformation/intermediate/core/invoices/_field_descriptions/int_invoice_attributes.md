#int_invoice_attributes

{% docs int_invoice_attributes__invoice_id %}
Primary key
{% enddocs %}

{% docs int_invoice_attributes__contract_id %}
References public.contract.id
{% enddocs %}

{% docs int_invoice_attributes__transformed_contract_oid %}
Transformed contract oid from Deel fees
{% enddocs %}

{% docs int_invoice_attributes__invoice_contract_type %}
Contract type attached to invoice, based on contract "contract type" data
{% enddocs %}

{% docs int_invoice_attributes__internal_invoice_contract_type %}
Contract type attached to invoice, based on "contract type" of internal data
{% enddocs %}

{% docs int_invoice_attributes__final_invoice_contract_type %}
Logic based on criteria for invoice_contract_type and internal_invoice_contract_type
{% enddocs %}

{% docs int_invoice_attributes__primary_product_code %}
Primary product code of the invoice, based on the contract types data generated in this same model
{% enddocs %}

{% docs int_invoice_attributes__first_due_date %}
First date the invoice was due at
{% enddocs %}

{% docs int_invoice_attributes__deleted_at %}
Timestamp when the invoice record was soft-deleted
{% enddocs %}

{% docs int_invoice_attributes___fivetran_deleted %}
Whether or not the record is deleted via Fivetran
{% enddocs %}

{% docs int_invoice_attributes___fivetran_synced %}
Timestamp of when the record was synced via Fivetran
{% enddocs %}

{% docs int_invoice_attributes__transformed_contractor_profile_id %}
Contract internal contractor profile id or invoice contractor profile id.
{% enddocs %}

{% docs int_invoice_attributes__transformed_client_profile_id %}
Contract internal client profile id or invoice (client) profile id
{% enddocs %}
