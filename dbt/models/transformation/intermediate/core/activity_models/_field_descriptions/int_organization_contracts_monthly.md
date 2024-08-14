## int_organization_contracts_monthly

{% docs int_organization_contracts_monthly__unique_key %}
Unique id for a record. A surrogate key created from date (month), organization, and business unit, and primary product code.
{% enddocs %}

{% docs int_organization_contracts_monthly__reporting_date %}
Month that the organization's contract activity occurred
{% enddocs %}

{% docs int_organization_contracts_monthly__contracts_active_monthly %}
Distinct count of contracts active for an organization in a given month. This is captured across all contract types and based on a contracts activation and deactivation dates.
{% enddocs %}

{% docs int_organization_contracts_monthly__contracts_active_eom %}
Distinct count of contracts active for an organization at the end of a given month. This is captured across all contract types and based on a contracts activation and deactivation dates.
{% enddocs %}

{% docs int_organization_contracts_monthly__contracts_payable_monthly %}
Total number of contracts with paid/issued invoices in a given month paid by the organization
{% enddocs %}

{% docs int_organization_contracts_monthly__contract_addons_active_monthly %}
TBD
{% enddocs %}

{% docs int_organization_contracts_monthly__is_organization_payable_monthly %}
Returns TRUE for organizations that have at least one contract with an issued/payable invoice in a given month. 
{% enddocs %}
