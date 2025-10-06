# int_organization_payables_monthly

{% docs int_organization_payables_monthly__unique_key %}
Unique id for a record. A surrogate key created from date (month), organization, and business unit, and primary product code.
{% enddocs %}

{% docs int_organization_payables_monthly__reporting_date %}
Month that the organization's invoice activity occurred
{% enddocs %}

{% docs int_organization_payables_monthly__organization_id %}
Unique ID for the organization, related to dim_organization
{% enddocs %}

{% docs int_organization_payables_monthly__contracts_payable %}
Total number of contracts with paid/issued invoices in a given month paid by the organization.
GP payables are based on gp_client_agreement contracts, which means entities are payable and not individual employees.
{% enddocs %}

{% docs int_organization_payables_monthly__contracts_payable_activated %}
Total number of contracts that became payable in a given month, but weren't payable in the previous month
{% enddocs %}

{% docs int_organization_payables_monthly__contracts_payable_deactivated %}
Total number of contracts that aren't payable in a given month, but were payable in the previous month
{% enddocs %}

{% docs int_organization_payables_monthly__has_contracts_payable_monthly %}
Returns TRUE for organizations that have at least one contract with an issued/payable invoice in a given month. 
{% enddocs %}

{% docs int_organization_payables_monthly__is_organization_payable_monthly %}
Returns TRUE for organizations that have at least one issued invoice in a given month. Exclusively invoices with a status of processing / paid, excluding credit notes, refunds, and deposits.
{% enddocs %}

{% docs int_organization_payables_monthly__invoices_issued %}
Total number of invoices issued for an organization in a given month
{% enddocs %}

{% docs int_organization_payables_monthly__invoice_issued_amount_usd %}
Invoice $ amount issued for an organization in a given month
{% enddocs %}

{% docs int_organization_payables_monthly__contracts_payable_new %}
Total number of contracts with paid/issued invoices for the first time EVER, in a given month paid by the organization 
{% enddocs %}

{% docs int_organization_payables_monthly__has_contracts_payable_new_monthly %}
Returns TRUE for organizations that have at least one contract with an issued/payable invoice for the first time ever in a given month. 
{% enddocs %}
