# stg_deel_peo__peo_employee_terminations

{% docs stg_deel_peo__peo_employee_terminations__peo_contract_id %}
Foreign key related to a peo contract
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__peo_employee_termination_id %}
Unique identifier for PEO Employee Termination
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__public_id %}
Record public unique id
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__termination_impact_id %}
The termination impact of this termination. Can be joined to termination_impacts table.
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__eligible_for_rehire %}
The flag to indicate if the employee is eligible for rehire
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__eligible_for_rehire_reason %}
The reason why the option eligible for rehire was selected
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__has_informed_employee %}
Flag indicating if employee has been informed of termination
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__is_sensitive %}
Flag indiciating if termination contains sensitive details
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__reason %}
Reason of the employee termination
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__status %}
Status of the termination
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__type %}
Type of the termination
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__desired_contract_end_date %}
Date of the desire end contract
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__created_at %}
Timestamp when PEO Termination was created
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__updated_at %}
Timestamp when PEO Termination was updated
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__custom_termination_reason_id %}
ID from the custom organization termination reason.
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__deel_termination_reason_id %}
ID of the termination reason table (stg_deel_public__termination_reasons)
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__severance_document_id %}
The severance document id.
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__considerations %}
Extra considerations regarding the termination to be used by Operations team.
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__employee_email %}
Personal employee email
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__has_severance %}
If the employee must receive severance.
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__missing_hours_from_cycle %}
Hours the employee has not completed from final payment cycle.
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__payment_method %}
The employee payment method
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__severance_amount %}
The severance amount if exists.
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__termination_impact %}
The termination impact.
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__time_off_unused_days %}
Confirmed employee unused hours for Time Off.
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__time_off_used_days %}
Confirmed employee used hours for Time Off.
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__time_off_vacation_days_policy %}
Policy for employee yearly vacation days.
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__final_payment_date %}
The date in which the employee will be paid the final sum.
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__termination_reason %}
The employee termination reason
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__severance_type %}
Type of calculation for severance amount.
{% enddocs %}