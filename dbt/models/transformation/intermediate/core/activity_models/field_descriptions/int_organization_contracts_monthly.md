## int_organization_contracts_monthly

{% docs int_organization_contracts_monthly__unique_key %}
Unique id for a record. A surrogate key created from date (month), organization, and business unit.
{% enddocs %}

{% docs int_organization_contracts_monthly__date %}
TBD
{% enddocs %}

{% docs int_organization_contracts_monthly__contracts_active %}
Distinct count of contracts active for an organization in a given month. This is captured across all contract types and based on a contracts activation and deactivation dates.
{% enddocs %}

{% docs int_organization_contracts_monthly__contracts_new %}
Distinct count of new contracts for an organization in a given month. This is across all contract types. New is defined as a contract within the same calendar month as activation.
{% enddocs %}

{% docs int_organization_contracts_monthly__addons_active %}
TBD
{% enddocs %}
