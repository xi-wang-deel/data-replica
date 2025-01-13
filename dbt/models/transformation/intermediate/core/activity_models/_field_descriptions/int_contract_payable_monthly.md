## int_contract_payable_monthly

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

{% docs int_contract_payable_monthly__is_payable %}
Boolean flag for contracts that were "invoiced" in a given month.
There are specific invoice statuses allowed for different contract types, to align with the invoice statuses allowed for Revenue recognition.
{% enddocs %}

{% docs int_contract_payable_monthly__is_payable_activated %}
Boolean flag for contracts that were not payable last month and payable this month.
Important to mention that's not related to the contract status or activation date.
{% enddocs %}

{% docs int_contract_payable_monthly__is_payable_deactivated %}
Boolean flag for contracts that were payable last month and not payable this month.
For the current month, this field is always false, meaning deactivations are only applicable to completed months.
Important to mention that's not related to the contract status or deactivation/completion date.
{% enddocs %}

{% docs int_contract_payable_monthly__previous_payable_cont %}
Boolean flag if the contract was payable in the previous month (relative to reporting_month).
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
