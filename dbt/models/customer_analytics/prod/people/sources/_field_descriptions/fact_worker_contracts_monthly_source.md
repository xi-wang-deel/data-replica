# fact_worker_contracts_monthly_source

{% docs fact_worker_contracts_monthly_source__contract_id %}
Contract ID
{% enddocs %}

{% docs fact_worker_contracts_monthly_source__hris_profile_id %}
HRIS Profile ID of the contract
{% enddocs %}

{% docs fact_worker_contracts_monthly_source__organization_id %}
Identifier for the organization
{% enddocs %}

{% docs fact_worker_contracts_monthly_source__is_on_deel %}
Boolean indicating whether the contract was on the Deel platform during the given month.
This is false for contracts on months wherein they were ongoing but not yet on the Deel platform.
{% enddocs %}

{% docs fact_worker_contracts_monthly_source__month %}
Month of activity
{% enddocs %}

{% docs fact_worker_contracts_monthly_source__unique_key %}
Unique key referring to the combination of Month + Contract ID
{% enddocs %}

{% docs fact_worker_contracts_monthly_source__actual_end_date %}
The actual end date of the contract
{% enddocs %}

{% docs fact_worker_contracts_monthly_source__end_date %}
The actual end date of the contract if actual end date is available. Otherwise, the expected end date of the contract.
{% enddocs %}

{% docs fact_worker_contracts_monthly_source__expected_end_date %}
The expected end date of the contract based on the initially agreed terms of employment/termination.
{% enddocs %}

{% docs fact_worker_contracts_monthly_source__first_work_date %}
The start date of the contract
{% enddocs %}
