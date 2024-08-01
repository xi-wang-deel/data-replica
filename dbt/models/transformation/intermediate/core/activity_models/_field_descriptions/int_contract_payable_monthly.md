
# int_contract_payable_monthly

{% docs int_contract_payable_monthly__unique_key %}
Unique key for each row. Based on contract id, issued_month, organization_id, and primary_product_code
{% enddocs %}

{% docs int_contract_payable_monthly__reporting_month %}
Equal to the invoice issued month
{% enddocs %}

{% docs int_contract_payable_monthly__issued_month %}
Month an invoice was issued
{% enddocs %}

{% docs int_contract_payable_monthly__contract_id %}
Foreign key to contract id field in public.contract
{% enddocs %}

{% docs int_contract_payable_monthly__organization_id %}
Foreign key to organization id field in public.organization
{% enddocs %}

{% docs int_contract_payable_monthly__is_new_contract %}
Boolean indicating if this is the first month a contract is payable
{% enddocs %}

{% docs int_contract_payable_monthly__invoices_payable %}
Count of invoices payable for that contract id in a given month
{% enddocs %}

{% docs int_contract_payable_monthly__amount_usd_payable %}
Sum of invoice payable amount for that contract id in a given month
{% enddocs %}
