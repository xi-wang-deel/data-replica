# ddd_int_terminations

{% docs ddd_int_terminations__termination_id %}
Unique Identifier of the Termination itself
{% enddocs %}

{% docs ddd_int_terminations__termination_impact %}
Impact of termination, primary values are Regrettable / Non-Regrettable.
Null for EOR Employees.
{% enddocs %}

{% docs ddd_int_terminations__termination_impact_id %}
Technical ID of Termination Impact.
Null for EOR Employees.
{% enddocs %}

{% docs ddd_int_terminations__termination_description %}
Termination description adding extra detail to the termination reason.
Null for EOR Employees.
{% enddocs %}

{% docs ddd_int_terminations__termination_reason %}
Termination Reason.
Null for EOR Employees.
{% enddocs %}

{% docs ddd_int_terminations__termination_created_at %}
Timestamp when termination was requested.
Null for EOR Employees.
{% enddocs %}

{% docs ddd_int_terminations__termination_reason_id %}
Unique identifier of the termination reason. Doesn't exist for EOR contracts.
Null for EOR Employees.
{% enddocs %}

{% docs ddd_int_terminations__termination_end_date %}
Final date when the contract termination was effective
{% enddocs %}

{% docs ddd_int_terminations__termination_updated_at %}
Timestamp when termination details were last updated.
Null for EOR Employees.
{% enddocs %}

{% docs ddd_int_terminations__is_termination_executed %}
Flag indicating if termination has been executed
{% enddocs %}

{% docs ddd_int_terminations__termination_initiated_by %}
Indicates whether termination was initiated by Client or Worker.
Null for EOR Employees.
{% enddocs %}

{% docs ddd_int_terminations__custom_termination_reason_id %}
Unique Identifier of the custom termination reason
{% enddocs %}

{% docs ddd_int_terminations__custom_termination_reason %}
Customized termination reason
{% enddocs %}

{% docs ddd_int_terminations__custom_termination_description %}
More detailed description of the customized termination reason
{% enddocs %}

{% docs ddd_int_terminations__contractor_termination_letter_status %}
Applies to Independent Contractor contracts only. 
Status of termination letter.
{% enddocs %}

{% docs ddd_int_terminations__number_of_offboarding_reminders_sent %}
Number of offboarding reminders sent via email.
{% enddocs %}

{% docs ddd_int_terminations__severance_amount %}
Amount of severance upon termination.
{% enddocs %}

{% docs ddd_int_terminations__deposit_refund_amount %}
Deposit amount to be refunded upon the contract's termination
{% enddocs %}

{% docs ddd_int_terminations__hris_confirmed_vacation_days_used %}
Applies to HRIS (Direct Employee) contracts only. Number of vacation days used.
{% enddocs %}

{% docs ddd_int_terminations__eor_time_off_used_current_year %}
Applies to EOR Contracts only. Number of time-off days used in the current year.
{% enddocs %}

{% docs ddd_int_terminations__eor_time_off_used_last_year %}
Applies to EOR Contracts only. Number of time-off days used last year.
{% enddocs %}

{% docs ddd_int_terminations__is_eligible_for_rehire %}
Flag indicating if the contract is eligible to be re-hired.
{% enddocs %}

{% docs ddd_int_terminations__eor_desired_end_date %}
Applies to EOR Contracts only. Original desired end date.
{% enddocs %}

{% docs ddd_int_terminations__termination_executed_by_deel_people_id %}
Profile ID of admin who executed the termination
{% enddocs %}

{% docs ddd_int_terminations__termination_executed_by_name %}
Name of admin who executed the termination
{% enddocs %}

{% docs ddd_int_terminations__termination_type %}
Indicates whether the termination is a RESIGNATION or a TERMINATION
{% enddocs %}