# fact_employee_contracts_monthly

{% docs fact_employee_contracts_monthly__unique_key %}
Surrogate key of contract_id and month fields. 
{% enddocs %}

{% docs fact_employee_contracts_monthly__month %}
Date trunc of the date dimension
{% enddocs %}

{% docs fact_employee_contracts_monthly__hris_profile_id %}
The profile id of a worker on Deel HRIS.
{% enddocs %}

{% docs fact_employee_contracts_monthly__job_title %}
Job title for the contract
{% enddocs %}

{% docs fact_employee_contracts_monthly__last_month_job_title %}
The job title for the contract in the previous month
{% enddocs %}

{% docs fact_employee_contracts_monthly__was_hired_this_month %}
Boolean indicating if the worker was hired in the shown month 
{% enddocs %}

{% docs fact_employee_contracts_monthly__is_active_first_day_of_month %}
Boolean indicating if the worker was active in the first day of the shown month 
{% enddocs %}

{% docs fact_employee_contracts_monthly__is_active_first_day_of_quarter %}
Boolean indicating if the worker was active in the first day of quarter of the shown month 
{% enddocs %}

{% docs fact_employee_contracts_monthly__is_active_first_day_of_year %}
Boolean indicating if the worker was active in the first day of year of the shown month 
{% enddocs %}

{% docs fact_employee_contracts_monthly__was_terminated_this_month %}
Boolean indicating if the contract was terminated in this month
{% enddocs %}

{% docs fact_employee_contracts_monthly__was_job_title_changed %}
Boolean indicating if the job title for the contract was changed from the previous month to this month
{% enddocs %}

{% docs fact_employee_contracts_monthly__was_active_on_last_day_of_month %}
Boolean indicating if the contract was active on the last day of month
{% enddocs %}

{% docs fact_employee_contracts_monthly__was_active_on_last_day_of_quarter %}
Boolean indicating if the contract was active on the last day of quarter
{% enddocs %}

{% docs fact_employee_contracts_monthly__is_key_hire %}
Boolean indicating if the contract is a key hire: president , director or head
{% enddocs %}
