# int_ba_benefits_change_report

{% docs int_ba_benefits_change_report__contract_id %}
ID of contract
{% enddocs %}

{% docs int_ba_benefits_change_report__created_at %}
When change type was created
{% enddocs %}

{% docs int_ba_benefits_change_report__change_type %}
Change type dependent on enrollment status or open enrollment or qualifying life event
{% enddocs %}

{% docs int_ba_benefits_change_report__employee_id %}
Employee profiel id
{% enddocs %}

{% docs int_ba_benefits_change_report__contract_oid %}
Admin contract oid
{% enddocs %}

{% docs int_ba_benefits_change_report__first_name %}
First name of employee/dependent
{% enddocs %}

{% docs int_ba_benefits_change_report__last_name %}
Last name of employee/dependent
{% enddocs %}

{% docs int_ba_benefits_change_report__gender %}
Gender name of employee/dependent
{% enddocs %}

{% docs int_ba_benefits_change_report__birth_date %}
DOB name of employee/dependent
{% enddocs %}

{% docs int_ba_benefits_change_report__social_security_number %}
SSN name of employee/dependent
{% enddocs %}

{% docs int_ba_benefits_change_report__status %}
Enrollment status of benefit
{% enddocs %}

{% docs int_ba_benefits_change_report__email %}
Email name of employee/dependent
{% enddocs %}

{% docs int_ba_benefits_change_report__address_line_1 %}
Address line 1 of employee/dependent
{% enddocs %}

{% docs int_ba_benefits_change_report__address_line_2 %}
Address line 2 of employee/dependent
{% enddocs %}

{% docs int_ba_benefits_change_report__city %}
City of employee/dependent
{% enddocs %}

{% docs int_ba_benefits_change_report__state %}
State of employee/dependent
{% enddocs %}

{% docs int_ba_benefits_change_report__zip %}
ZIP of employee/dependent
{% enddocs %}

{% docs int_ba_benefits_change_report__home_phone %}
Home phone of employee/dependent
{% enddocs %}

{% docs int_ba_benefits_change_report__work_phone %}
Work phone of employee/dependent
{% enddocs %}

{% docs int_ba_benefits_change_report__is_full_time_student %}
Whether dependent is a full time student
{% enddocs %}

{% docs int_ba_benefits_change_report__is_tobacco_user %}
Whether dependent/employee is a smoker
{% enddocs %}

{% docs int_ba_benefits_change_report__has_disability %}
Whether dependent/employee has a disability
{% enddocs %}

{% docs int_ba_benefits_change_report__start_at %}
When the benefits starts 
{% enddocs %}

{% docs int_ba_benefits_change_report__end_at %}
When the benefit ends
{% enddocs %}

{% docs int_ba_benefits_change_report__job_title %}
Job title of employee/dependent
{% enddocs %}

{% docs int_ba_benefits_change_report__salary %}
Salary of employee/dependent
{% enddocs %}

{% docs int_ba_benefits_change_report__salary_currency %}
Salary currency of employee/dependent
{% enddocs %}

{% docs int_ba_benefits_change_report__enrollment_status %}
Benefit enrollment status
{% enddocs %}

{% docs int_ba_benefits_change_report__first_billing_at %}
Corresponds to the first billing date of the benefit
{% enddocs %}

{% docs int_ba_benefits_change_report__benefit_end_date %}
Benefit end date as per benefts admin table
{% enddocs %}

{% docs int_ba_benefits_change_report__employee_selected_provider_name %}
Employee selected provider name
{% enddocs %}

{% docs int_ba_benefits_change_report__employee_period_contribution %}
Period contribution of employee
{% enddocs %}

{% docs int_ba_benefits_change_report__employee_contribution_value %}
Value contribution of employee
{% enddocs %}

{% docs int_ba_benefits_change_report__employee_contribution_type %}
Contribution type of employee
{% enddocs %}

{% docs int_ba_benefits_change_report__qle_event %}
QLE event type
{% enddocs %}

{% docs int_ba_benefits_change_report__qle_date %}
QLE date
{% enddocs %}

{% docs int_ba_benefits_change_report__qle_status %}
QLE status
{% enddocs %}

{% docs int_ba_benefits_change_report__contribution_period %}
The period in which the benefit contribution cost is charged to the Employee
{% enddocs %}

{% docs int_ba_benefits_change_report__client_period_contribution %}
The periodic contribution cost the Client has to pay for the benefit. Client and Employee contributions add up to the total benefit cost. This price period is based on contributionPeriod {% enddocs %}

{% docs int_ba_benefits_change_report__total_period_contribution %}
Client period contribution + employee period contribution
{% enddocs %}

{% docs int_ba_benefits_change_report__unique_key %}
Unique key made of benefit_contract_id, contract_id, social_security_number, relation_type
{% enddocs %}

{% docs int_ba_benefits_change_report__union_table %}
Indicator of whether the row comes from the main benefits table (CONTRACT_BENEFIT) or the dependents table (DEPENDENT)
{% enddocs %}

{% docs int_ba_benefits_change_report__change_event %}
The event corresponding to the change. Either NEW_HIRE, QLE, or OPEN_ENROLLMENT
{% enddocs %}

{% docs int_ba_benefits_change_report__relation_type %}
EMPLOYEE if the row corresponds to the enrolled employee, otherwise one of the following dependent values: SPOUSE, CHILD, BENEFICIARY
{% enddocs %}