{% docs int_work_statements__invite_sent_at %}
This is the timestamp of the invite sent by the client to a teammate (also client) to sign the contract on their behalf.
Taking the last invitation in case of multiple invitations sent.
{% enddocs %}

{% docs int_variable_compensation_activity__date %}
Any day from 2022-01-01 until current date
{% enddocs %}

{% docs int_variable_compensation_activity__unique_key %}
Primary key
{% enddocs %}

{% docs int_variable_compensation_activity__activated_at %}
Timestamp where the variable compensation becomes active
{% enddocs %}

{% docs int_variable_compensation_activity__deactivated_at %}
Timsetamp where the variable compensation becomes deactived
{% enddocs %}



# int_hris_termination_step_duration

{% docs int_hris_termination_step_duration_unique_key %}
Unique key for each row
{% enddocs %}

{% docs int_hris_termination_step_duration_termination_details_id %}
FK to termination details table
{% enddocs %}

{% docs int_hris_termination_step_duration_action %}
Name of termination step
{% enddocs %}

{% docs int_hris_termination_step_duration_is_current_step %}
Boolean to mark current step
{% enddocs %}

{% docs int_hris_termination_step_duration_is_final_step %}
Boolean for if this is final step
{% enddocs %}

{% docs int_hris_termination_step_duration_created_at %}
Timestamp for when termination record entered this step
{% enddocs %}

{% docs int_hris_termination_step_duration_minutes_in_step %}
Number of minutes that termination was in that step
{% enddocs %}


# int_all_contracts_activation_dates

{% docs int_all_contracts_activation_dates__contract_oid %}
Contract_oid from contracts table
{% enddocs %}

{% docs int_all_contracts_activation_dates__contract_type_group %}
Shows the type of contract. There are 3 main contract types deel has;
1. IC
    a. Pay as you go: pay_as_you_go_time_based, payg_tasks
    b. Fixed-term contract: ongoing_time_based
    c. Milestone: payg_milestones
2. EOR: eor
3. Direct Employee
    a. GP: global_payroll
    b. HRIS: hris_direct_employee
{% enddocs %}

{% docs int_all_contracts_activation_dates__activated_at %}
Timestamp where the contract becomes active (activation logic is different for each contract type)
{% enddocs %}

{% docs int_all_contracts_activation_dates__deactivated_at %}
Timestamp where the contract becomes deactive (deactivation logic is different for each contract type)
{% enddocs %}

{% docs int_all_contracts_activation_dates__is_active_now %}
Boolean showing whether the contract is currently active or not
{% enddocs %}
