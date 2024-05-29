
# dim_deel_employment_employments

{% docs deel_employment__dim_deel_employment_employments__contract_status %}
Original status in the global_payroll contract
{% enddocs %}

{% docs deel_employment__dim_deel_employment_employments__actual_contract_status %}
Actual contract status depending on payroll events of the employment
{% enddocs %}

{% docs deel_employment__dim_deel_employment_employments__actual_contract_type %}
{% enddocs %}

{% docs deel_employment__dim_deel_employment_employments__eor_pay_day %}
Date (number, day of month) the EOR is paid 
{% enddocs %}

{% docs deel_employment__dim_deel_employment_employments__starter_cycle_start_date %}
Start date of employee's payroll cycle with starter label
{% enddocs %}

{% docs deel_employment__dim_deel_employment_employments__leaver_cycle_start_date %}
Start date of employee's first payroll cycle with leaver label
{% enddocs %}

{% docs deel_employment__dim_deel_employment_employments__first_cycle_generated_start_date %}
Start date of employee's first payroll cycle at deel
{% enddocs %}

{% docs deel_employment__dim_deel_employment_employments__last_cycle_generated_start_date %}
Start date of employee's last generated payroll cycle at deel, including one-off payments after termination
{% enddocs %}

{% docs deel_employment__dim_deel_employment_employments__last_payment_at %}
Last payment date for the contract
{% enddocs %}

{% docs deel_employment__dim_deel_employment_employments__eor_expected_pay_date %}
Expected pay date for eor entity. We take the min() end date from raw here in case there are multiple records
{% enddocs %}

{% docs deel_employment__dim_deel_employment_employments__registered_by_icp_date %}
Date of employee's registered in the ICP system. It can be used as a employee`s onboarding date
{% enddocs %}

{% docs deel_employment__dim_deel_employment_employments__is_registered_by_icp %}
Boolean flag to identify if employee is registered n ICP system
{% enddocs %}

{% docs deel_employment__dim_deel_employment_employments__is_onboarding_integrated_api %}
Boolean flag to identify if the onboarding integration between ICP system and payroll system was done by API/bot 
{% enddocs %}
