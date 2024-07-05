
# int_organization_contracts_daily

{% docs int_organization_contracts_daily__unique_key %}
Unique id for a record. A surrogate key created from date, organization, and business unit, and primary product code.
{% enddocs %}

{% docs int_organization_contracts_daily__reporting_date %}
Day that the organization's contract activity occurred
{% enddocs %}

{% docs int_organization_contracts_daily__organization_id %}
Deel organization identifier sourced from the contract object
{% enddocs %}

{% docs int_organization_contracts_daily__contracts_active_daily %}
Distinct count of contracts active for an organization in a given day. This is captured across all contract types and based on a contracts activation and deactivation dates.
{% enddocs %}

{% docs int_organization_contracts_daily__contracts_new_daily %}
Distinct count of new contracts for an organization in a given day. This is across all contract types. New is defined as a contract within the same calendar month as activation.
{% enddocs %}

{% docs int_organization_contracts_daily__contracts_ended %}
Number of contracts that ended (is_last_day_of_work = true) for an organization in given time period.
{% enddocs %}

{% docs int_organization_contracts_daily__terminations_executed %}
Number of terminations executed by an organization in given time period. This is captured across all contacts types.
{% enddocs %}

{% docs int_organization_contracts_daily__terminations_addressable_executed %}
Number of addressable terminations executed by an organization in given time period. This is captured across all contract types. Addressable logic is defined per contract type.
{% enddocs %}

{% docs int_organization_contracts_daily__contract_addons_active_daily %}
TBD
{% enddocs %}
