# int_retention_core_contracts_monthly

{% docs int_retention_core_contracts_monthly__unique_key %}
Unique key created by reporting month and contract id.
{% enddocs %}

{% docs int_retention_core_contracts_monthly__reporting_month %}
Granularity of date the model reports on.
{% enddocs %}

{% docs int_retention_core_contracts_monthly__first_retained_date_in_month %}
The earliest date in the month where the customer was flagged as is_retained_on_date = true.
{% enddocs %}

{% docs int_retention_core_contracts_monthly__last_retained_date_in_month %}
The latest date in the month where the customer was flagged as is_retained_on_date = true.
{% enddocs %}

{% docs int_retention_core_contracts_monthly__is_retained_start_of_month %}
The first retained date in the next month, for the same contract.
{% enddocs %}

{% docs int_retention_core_contracts_monthly__is_retained_end_of_month %}
The last retained date in the previous month, for the same contract.
{% enddocs %}

{% docs int_retention_core_contracts_monthly__contract_retention_status %}
Categorizes a contract’s retention lifecycle status for a given reporting month, based on whether the contract was retained at the start and/or end of the month and whether it’s the first month of retention.
{% enddocs %}

{% docs int_retention_core_contracts_monthly__new_date %}
The first date the contract was considered retained, only populated if this is the contract’s first retained month.
{% enddocs %}

{% docs int_retention_core_contracts_monthly__churn_date %}
The last date the contract was retained in the month — used as the churn event date when applicable.
{% enddocs %}

{% docs int_retention_core_contracts_monthly__return_date %}
The first retained date in a month where a contract reactivates (returns).
{% enddocs %}