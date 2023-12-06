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

{% docs int_all_contracts_activation_dates__contract_id %}
Contract_id from contracts table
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
4. PEO: peo
{% enddocs %}

{% docs int_all_contracts_activation_dates__contract_type_main %}
Main contract type:
1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
2. EOR
3. GP
4. HRIS
5. PEO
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

{% docs int_ba_benefits_change_report__relation_type %}
Employee or Dependent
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

{% docs int_ba_benefits_change_report__benefit_effective_date %}
Effective date of the benefit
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


# int_contracts

{% docs int_contracts__contract_po_number %}
PO number attached to the contract from contract custom fields.
{% enddocs %}


# int_all_contracts_activity

{% docs int_all_contracts_activity__unique_key %}
Primary key
{% enddocs %}

{% docs int_all_contracts_activity__date %}
Any day from 2018 until current date
{% enddocs %}

{% docs int_all_contracts_activity__is_month_last_day_or_now %}
Whether the date is the last day of the given month or the current date
{% enddocs %}

{% docs int_all_contracts_activity__contract_id %}
ID of the contract
{% enddocs %}

{% docs int_all_contracts_activity__client_profile_id %}
Client profile ID
{% enddocs %}

{% docs int_all_contracts_activity__contractor_profile_id %}
Link to the contractor profile ID
{% enddocs %}

{% docs int_all_contracts_activity__client_legal_entity_id %}
Client legal entity ID
{% enddocs %}

{% docs int_all_contracts_activity__organization_id %}
Organization ID
{% enddocs %}

{% docs int_all_contracts_activity__is_shielded %}
Boolean flag to identify if contract is shielded. Only IC contracts can be shielded.
{% enddocs %}

{% docs int_all_contracts_activity__is_internal %}
Boolean flag to identify if contract is deel internal eor contract.
{% enddocs %}
