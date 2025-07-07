# int_monthly_employee_benefits_healthcare

{% docs int_monthly_employee_benefits_healthcare__unique_key %}
Table unique key generated based on contract_oid, reported_month, provider & plan
{% enddocs %}

{% docs int_monthly_employee_benefits_healthcare__number_of_duplicate_records %}
Number of extra records in the source table that were an exact match with the record
{% enddocs %}

{% docs int_monthly_employee_benefits_healthcare__is_numeric_contract_oid %}
Boolean, True if contract oid is number-like instead of a typical symbol combination
{% enddocs %}