{% docs int_work_statements__invite_sent_at %}
This is the timestamp of the invite sent by the client to a teammate (also client) to sign the contract on their behalf.
Taking the last invitation in case of multiple invitations sent.
{% enddocs %}

{% docs int_work_statements__next_or_current_effective_date %}
Payment cycle can be changed in the contract, so this field shows till what date payment cycle is valid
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

# int_hris_termination_details
{% docs int_hris_termination_details__total_processing_minutes %}
Total processing time in minutes for that termination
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
    c. CMOD: contractor_outside_deel
4. PEO: peo
{% enddocs %}

{% docs int_all_contracts_activation_dates__contract_type_main %}
Main contract type:
1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
2. EOR
3. GP
4. HRIS
5. PEO
6. CMOD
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

{% docs int_contracts__hiring_objective %}
Reason for hiring the given IC or EOR contract. Applies to IC and EOR only.
{% enddocs %}

{% docs int_contracts__hiring_objective_details %}
Extended details on the reason for hiring the given IC or EOR contract (nullable field). Applies to IC and EOR only.
{% enddocs %}

{% docs int_contracts__seniority_name %}
Job seniority name
{% enddocs %}

{% docs int_contracts__i9_sections_1_status %}
I9 section 1 status
{% enddocs %}

{% docs int_contracts__i9_sections_2_status %}
I9 section 2 status
{% enddocs %}

{% docs int_contracts__payment_cycle_status %}
Contract's payment cycle status
{% enddocs %}

{% docs int_contracts__created_date_category %}
Category for contract creation date (created in the last 30 days or +30 days ago)
{% enddocs %}

{% docs int_contracts__seniority_level %}
Job seniority level
{% enddocs %}

{% docs int_contracts__is_shielded %}
Boolean flag to identify if contract is shielded
{% enddocs %}

{% docs int_contracts__is_premium %}
Boolean flag to identify if contract is premium
{% enddocs %}

{% docs int_contracts__is_latest_contract_for_worker %}
Boolean flag (true/false) to identify if contract is latest contract
{% enddocs %}

{% docs int_contracts__was_in_mass_upload %}
 True if the contract was created using the mass upload tool from the add people page
{% enddocs %}

{% docs int_contracts__has_background_check %}
True if the contract is associated with a background check
{% enddocs %}

{% docs int_contracts__has_pending_ws %}
Boolean flag to identify if the contract has pending work statement
{% enddocs %}

{% docs int_contracts__is_salary_insight_match %}
Boolean flag to identify if contract is match for salary insights product
{% enddocs %}

{% docs int_contracts__is_w9_tax_form_required %}
Boolean flag to identify if w9 tax form is required
{% enddocs %}

{% docs int_contracts__has_w9_tax_form_uploaded %}
Boolean flag to identify if w9 tax form is uploaded
{% enddocs %}

{% docs int_contracts__has_start_date_on_creation %}
Boolean flag to identify if the contract had any start date during contract creation
{% enddocs %}

{% docs int_contracts__has_end_date_on_creation %}
Boolean flag to identify if the contract had any end date during contract creation
{% enddocs %}

{% docs int_contracts__has_misclassification_signal %}
Boolean flag to identify if contract has a missclassification signal
{% enddocs %}

{% docs int_contracts__first_payment_at %}
Contract's first payment date
{% enddocs %}

{% docs int_contracts__last_payment_at %}
Last payment date for the contract
{% enddocs %}

{% docs int_contracts__next_payment_due_at %}
Contract's next payment due date
{% enddocs %}

{% docs int_contracts__people_list_status %} 
Is the status that shows up in App People List for each workers status
{% enddocs %}

{% docs int_contracts__has_work_visa %} 
Boolean flag to identify if worker has work visa from contract object
{% enddocs %}

{% docs int_contracts__has_mobility_management_fee_subscription %} 
Indicates if a contract has a subscription in mobility.subscriptions
{% enddocs %}

{% docs int_contracts__has_work_submitted_payg %} 
Indicates if a payg contract has work submitted during current month. Criteria:
status not in ('new', 'not_payable', 'declined') and type not in ('deduction', 'time_off')
{% enddocs %}

{% docs int_contracts__has_benefits %} 
Boolean flag to identify contacts with benefits
{% enddocs %}

{% docs int_contracts__current_tags %} 
Name from the tags object
{% enddocs %}

{% docs int_contracts__compensation_currency %} 
Currency chosen by the contract in the term of employment to receive the money
{% enddocs %}

{% docs int_contracts__compensation_scale %} 
Contract compensation scale
{% enddocs %}

{% docs int_contracts__compensation_rate %} 
The compensation rate (gross value) in contract payment currency
{% enddocs %}

{% docs int_contracts__annualized_compensation_estimated_usd %} 
The estimated annual gross compensation in USD. The FX rate used for conversion is the most recent value (current_date). Value in contract payment currency. It is null for HOURLY scale (except for ongoing_time_based IC contract type and hourly EOR) and CUSTOM compensation scale
{% enddocs %}

{% docs int_contracts__annualized_compensation_estimated %} 
Estimated annual gross compensation, based on compensation and salary scale. For conversion, a year has approximately 52,143 weeks, 12 months and 260 working days. Value in contract payment currency. It is null for HOURLY scale (except for ongoing_time_based IC contract type and hourly EOR) and CUSTOM compensation scale
{% enddocs %}

{% docs int_contracts__compensation_rate_usd %} 
The compensation rate (gross value) in USD. The FX rate used for conversion is the most recent value (current_date)
{% enddocs %}

{% docs int_contracts__is_hourly_compensation %} 
TRUE if the compensation scale is hourly
{% enddocs %}

{% docs int_contracts__confidence %} 
Confidence level from salaryinsights table
{% enddocs %}

{% docs int_contracts__payment_cycle_scale %} 
Cycle scale from work statements
{% enddocs %}

{% docs int_contracts__new_or_renewal_payment %} 
Shows the status of the payment, whether it is a new or a renewal.
{% enddocs %}

{% docs int_contracts__ic_paid_work_last_complete_month %} 
Total amount paid to the contractor for the submitted work in the last complete month (USD)
{% enddocs %}

{% docs int_contracts__ic_contractor_invited_at %} 
Timestamp of the last invitation sent by the creator of the contract (client) to the other signing party (contractor)
{% enddocs %}

{% docs int_contracts__start_date %} 
Date when the employment starts
{% enddocs %}

{% docs int_contracts__expected_end_date %} 
Date when the employment is expected to end
{% enddocs %}

{% docs int_contracts__actual_end_date %} 
Date when the employment ends
{% enddocs %}

{% docs int_contracts__end_date %} 
Date when the employment ends. In case of missing the end date, the expected end date will be stored
{% enddocs %}

{% docs int_contracts__employment_term_effective_date %} 
The first date on which the employment contract takes effect. It is null for HRIS contract type and missing contracts
{% enddocs %}

{% docs int_contracts__ic_client_invited_at %} 
Timestamp of the last invitation sent by the creator of the contract (contractor) to the other signing party (client)
{% enddocs %}

{% docs int_contracts__eor_start_date_buffer %}
Buffer for start date of eor employee
{% enddocs %}

{% docs int_contracts__last_status_updated_at %}
Timestamp of last update of status field
{% enddocs %}

{% docs int_contracts__email_onboarded_at %} 
 Date when an email started to use the platform or was deemed Onboarded
{% enddocs %}

{% docs int_contracts__first_client_invoice_at %}
The first instance when the user pays or gets paid through Deel
{% enddocs %}

{% docs int_contracts__last_paid_invoice %}
Timestamp of the last paid invoice (only consider type PAYMENT)
{% enddocs %}

{% docs int_contracts__is_contract_terminated %}
Boolean showing whether the contract is terminated or not
{% enddocs %}

{% docs int_contracts__hourly_report_type %}
Type of the last line item
{% enddocs %}

{% docs int_contracts__hourly_report_status %}
Status of the last line item
{% enddocs %}

{% docs int_contracts__latest_hourly_report_reported_at %}
When the last line item was reported
{% enddocs %}

{% docs int_contracts__cdd1_status %}
Status of the last cdd1 screening
{% enddocs %}

{% docs int_contracts__cdd1_created_at %}
Timestamp of creation of the cdd1 screening
{% enddocs %}

{% docs int_contracts__cdd1_updated_at %}
Timestamp of update of the cdd1 screening
{% enddocs %}

{% docs int_contracts__cdd2_status %}
Status of the cdd1 screening
{% enddocs %}

{% docs int_contracts__cdd2_created_at %}
Timestamp of creation of the  cdd1 screening
{% enddocs %}

{% docs int_contracts__cdd2_updated_at %}
Timestamp of update of the cdd1 screening
{% enddocs %}

{% docs int_contracts__has_nda_active %}
Shows whether there is any ndas active related to this contract
{% enddocs %}

{% docs int_contracts__has_dpa_active %}
Shows whether there is any dpa active related to this contract
{% enddocs %}

{% docs int_contracts__has_hofy_active %}
Shows whether there is any hofy equipment active related to this contract
{% enddocs %}

{% docs int_contracts__has_travel_insurance_active %}
Shows whether there is any travel_insurance active related to this contract
{% enddocs %}

{% docs int_contracts__has_wework_active %}
Shows whether there is any wework access active related to this contract
{% enddocs %}

{% docs int_contracts__has_provided_equipment_active %}
Shows whether there is any active provided equipment related to this contract
{% enddocs %}

{% docs int_contracts__worker_profile_id %}
This is the profile id that corresponds to the contractor_profile_id of the relevant contract.
For eor contracts, this shows the contractor_profile_id of the corresponding employee contract
{% enddocs %}

{% docs int_contracts__organization_country %}
2 letter org country code
{% enddocs %}

{% docs int_contracts__org_country_official_name %}
Official name of the org country
{% enddocs %}

{% docs int_contracts__org_country_deel_region %}
Region the org country is in, as defined by the RevOps team
{% enddocs %}

{% docs int_contracts__org_country_sub_region %}
Sub-region the org country is in, as defined by the RevOps team
{% enddocs %}

{% docs int_contracts__org_country_id %}
Numeric ID of the org country
{% enddocs %}

{% docs int_contracts__org_country_common_name %}
Common name of the org country
{% enddocs %}

{% docs int_contracts__worker_country %}
2 letter worker country code
{% enddocs %}

{% docs int_contracts__worker_country_official_name %}
Official name of the worker country
{% enddocs %}

{% docs int_contracts__worker_country_deel_region %}
Region the worker country is in, as defined by the RevOps team
{% enddocs %}

{% docs int_contracts__worker_country_sub_region %}
Sub-region the worker country is in, as defined by the RevOps team
{% enddocs %}

{% docs int_contracts__worker_country_id %}
Numeric ID of the worker country
{% enddocs %}

{% docs int_contracts__worker_country_common_name %}
Common name of the worker country
{% enddocs %}

{% docs int_contracts__client_country %}
2 letter client country code
{% enddocs %}

{% docs int_contracts__client_deel_region %}
Region the client country is in, as defined by the RevOps team
{% enddocs %}

{% docs int_contracts__client_sub_region %}
Sub-region the client country is in, as defined by the RevOps team
{% enddocs %}

{% docs int_contracts__client_country_id %}
Numeric ID of the client country
{% enddocs %}

{% docs int_contracts__worker_country_full_name %}
Full name of the worker country
{% enddocs %}

{% docs int_contracts__client_country_full_name %}
Full name of the client country
{% enddocs %}

{% docs int_contracts__org_country_full_name %}
Full name of the org country
{% enddocs %}

{% docs int_contracts__is_abandoned_ic_contract %}
Returns true if it has been more than 4 months since last invoice submission for that ic contract.
{% enddocs %}

{% docs int_contracts__cdd1_screening_number_per_organization %}
Number of screening made per organization
{% enddocs %}

{% docs int_contracts__cdd1_date_of_screening %}
Date of the screening if organization has at least 1 screening
{% enddocs %}

{% docs int_contracts__account_owner_id %}
Id of the account owner
{% enddocs %}

{% docs int_contracts__account_owner_manager_id %}
Id of the manager of the account owner
{% enddocs %}

{% docs int_contracts__account_owner_name %}
Name of the account owner
{% enddocs %}

{% docs int_contracts__account_owner_products %}
Products of account owner
{% enddocs %}

{% docs int_contracts__is_account_owner_active %}
True if the account owner is active atm
{% enddocs %}

{% docs int_contracts__account_owner_manager_name %}
Manager name of the account owner
{% enddocs %}

{% docs int_contracts__csm_name %}
Csm name
{% enddocs %}

{% docs int_contracts__csm_email %}
Csm email
{% enddocs %}

{% docs int_contracts__csm_manager_name %}
Csm's manager name
{% enddocs %}

{% docs int_contracts__csm_segment %}
Csm segment
{% enddocs %}

{% docs int_contracts__csm_title %}
Csm title
{% enddocs %}

{% docs int_contracts__csm_sub_department %}
Csm sub department
{% enddocs %}

{% docs int_contracts__is_usp_embedded_contract %}
TRUE for US Payroll (USP) contracts, also called Embedded Payroll. USP is not a type of contract in itself, it is a global payroll contract, but with specificities of the payroll process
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

{% docs int_all_contracts_activity__is_active %}
Boolean flag to identify if a contract is active on a given date. Note that we count a contract as active on the day of deactivation.
{% enddocs %}

{% docs int_all_contracts_activity__is_new %}
Boolean flag to identify if a contract is new. We count contracts as new during the first calendar month of activation. For example, if a contract is activated on the 15th, they will be considered new until the end of the month.
{% enddocs %}

{% docs int_all_contracts_activity__is_terminated %}
Boolean flag to identify if a contract is terminated on a given date. We utilize the termination_end_date to capture the actual termination record.
{% enddocs %}

{% docs int_all_contracts_activity__is_first_day_of_work %}
Boolean flag to identify if a contract began work on a given day. This field correlates to the start_date value associated with the contract.
{% enddocs %}

{% docs int_all_contracts_activity__is_last_day_of_work %}
Boolean flag to identify if a contract stopped work on a given day. This field correlates to the end_date value associated with the contract.
{% enddocs %}

{% docs int_all_contracts_activity__is_termination_addressable %}
Boolean flag to identify if the termination that occurred on a given date was due to an addressable reason. 
{% enddocs %}




# int_contract_movements
{% docs int_contract_movements__unique_key %}
Unique key
{% enddocs %}

{% docs int_contract_movements__hris_profile_id %}
Reference to profile on hris_profiles table
{% enddocs %}

{% docs int_contract_movements__organization_id %}
Related id to organization table
{% enddocs %}

{% docs int_contract_movements__activated_at_next %}
Timestamp when the next contract is activated
{% enddocs %}

{% docs int_contract_movements__activated_at %}
Timestamp when the previous contract is activated
{% enddocs %}

{% docs int_contract_movements__is_activated_before_reactivation %}
Boolean showing whether the next contract is activated before the deactivation of the previous contract.
{% enddocs %}

{% docs int_contract_movements__active_duration_next %}
Duration in days when the next contract stayed active
{% enddocs %}

{% docs int_contract_movements__active_duration %}
Duration in days when the previous contract stayed active
{% enddocs %}

{% docs int_contract_movements__avg_monthly_revenue_next %}
Avg monthly revenue generated by the next contract
{% enddocs %}

{% docs int_contract_movements__avg_monthly_revenue %}
Avg monthly revenue generated by the prev contract
{% enddocs %}

{% docs int_contract_movements__contract_id_next %}
Id of the next contract
{% enddocs %}

{% docs int_contract_movements__contract_id %}
Id of the previous contract
{% enddocs %}

{% docs int_contract_movements__contract_type_group_next %}
Contract type group of the next contract
{% enddocs %}

{% docs int_contract_movements__contract_type_group %}
Contract type group of the previous contract
{% enddocs %}

{% docs int_contract_movements__contract_type_main_next %}
Contract type main of the next contract
{% enddocs %}

{% docs int_contract_movements__contract_type_main %}
Contract type main of the previous contract
{% enddocs %}

{% docs int_contract_movements__days_to_reactivate %}
Days between the deactivation of the previous contract and activation of the contract
{% enddocs %}

{% docs int_contract_movements__deactivated_at_next %}
Timestamp when the next contract is deactivated
{% enddocs %}

{% docs int_contract_movements__deactivated_at %}
Timestamp when the previous contract is deactivated
{% enddocs %}

{% docs int_contract_movements__reactivation_is_within_abs90_days %}
Boolean showing if days between prev contract deactivation and next contract activation is within -90 and 90 days.
{% enddocs %}

{% docs int_contract_movements__total_revenue_diff %}
Difference between total revenue generated between the previous and next contract
{% enddocs %}

{% docs int_contract_movements__total_revenue_next %}
Total revenue generated from the next contract
{% enddocs %}

{% docs int_contract_movements__total_revenue %}
Total revenue generated from the previous contract
{% enddocs %}

 # int_ic_contract_terminations

{% docs int_ic_contract_terminations__contract_id %}
Numerical contract D from Deel platform
{% enddocs %}

{% docs int_ic_contract_terminations__contract_termination_id %}
Numerical ID for the table record
{% enddocs %}

{% docs int_ic_contract_terminations__initiated_by_profile_id %}
Profile ID of the user who started the termination
{% enddocs %}

{% docs int_ic_contract_terminations__organization_id %}
Numberical ID of the organization
{% enddocs %}

{% docs int_ic_contract_terminations__termination_letter_file_id %}
File ID for the termination letter
{% enddocs %}

{% docs int_ic_contract_terminations__termination_letter_id %}
id for the termination letter
{% enddocs %}

{% docs int_ic_contract_terminations__termination_reason_id %}
Id for the termination reason
{% enddocs %}

{% docs int_ic_contract_terminations__cancel_signature_reason %}
reason for cancelling the signature of the termination letter
{% enddocs %}

{% docs int_ic_contract_terminations__contract_type %}
Type of contract (payg tasks, time based, etc.)
{% enddocs %}

{% docs int_ic_contract_terminations__contract_type_group %}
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

{% docs int_ic_contract_terminations__description %}
Contract description
{% enddocs %}

{% docs int_ic_contract_terminations__frequency %}
frequency of termination reason (COMMON, MOST_COMMON, LESS_COMMON)
{% enddocs %}

{% docs int_ic_contract_terminations__initiated_by_side %}
CONTRACTOR | CLIENT - side who initiate termination
{% enddocs %}

{% docs int_ic_contract_terminations__is_addressable %}
True if the IC termination is addressable
{% enddocs %}

{% docs int_ic_contract_terminations__is_termination_letter_signed %}
"If the termination letter has been signed by both parties or does not need a signature"
{% enddocs %}

{% docs int_ic_contract_terminations__signature_requirement_type %}
what type of signature is required from this termination letter
{% enddocs %}

{% docs int_ic_contract_terminations__termination_reason %}
name of termination reason
{% enddocs %}

{% docs int_ic_contract_terminations__termination_type %}
type of termination reason (BOTH, CLIENT, CONTRACTOR)
{% enddocs %}

{% docs int_ic_contract_terminations__created_at %}
timestamp for the last time the record was created
{% enddocs %}

{% docs int_ic_contract_terminations__termination_letter_client_signed_at %}
timestamp for the client signing the termination letter
{% enddocs %}

{% docs int_ic_contract_terminations__termination_letter_created_at %}
timestamp for the creation of the termination letter
{% enddocs %}

{% docs int_ic_contract_terminations__termination_letter_signed_at %}
timestamp for both parties signing the termination letter
{% enddocs %}

{% docs int_ic_contract_terminations__termination_letter_worker_signed_at %}
timestamp for the worker signing the termination letter
{% enddocs %}

{% docs int_ic_contract_terminations__updated_at %}
timestamp for the last time the record was updated
{% enddocs %}

# int_contract_terminations

{% docs int_contract_terminations__contract_id %}
Contract ID of contract being terminated. 
For EOR terminations, corresponds to contract where contract_type = 'eor'
{% enddocs %}

{% docs int_contract_terminations__termination_id %}
Termination id
{% enddocs %}

{% docs int_contract_terminations__termination_type %}
Type of the termination
{% enddocs %} 

{% docs int_contract_terminations__contract_type_main %}
Corresponds to contract_type_main on Contracts table ('ic' or 'eor')
{% enddocs %}

{% docs int_contract_terminations__is_termination_addressable %}
True if the termination is addressable
{% enddocs %}

{% docs int_contract_terminations__termination_description %}
Human-readable termination description
{% enddocs %}

{% docs int_contract_terminations__termination_reason %}
Technical name indicating termination reason 
{% enddocs %}

{% docs int_contract_terminations__termination_created_at %}
When termination flow was created (requested)
{% enddocs %}

{% docs int_contract_terminations__termination_reason_id %}
Id of the termination reason. Doesn't exist for eor contracts.
{% enddocs %}

{% docs int_contract_terminations__termination_end_date %}
Actual end date associated with the termination object for the contract
{% enddocs %}

# int_employment_terms

{% docs int_employment_terms__client_legal_entity_id %}
Client legal entity ID. Reference to legal entity model
{% enddocs %}

{% docs int_employment_terms__contract_oid %}
Hashed ID for the contract, used on Deel Platform
{% enddocs %}

{% docs int_employment_terms__contract_id %}
Reference to contract model
{% enddocs %}

{% docs int_employment_terms__employment_terms_id %}
Reference to employment.employment_terms data source
{% enddocs %}

{% docs int_employment_terms__hris_employment_id %}
Reference to the public.hris_employment data source. All records except the missing contracts, is_missing_contracts = TRUE, have a hris_employment_id 
{% enddocs %}

{% docs int_employment_terms__hris_profile_id %}
Reference to profile on public.hris_profiles table data source
{% enddocs %}

{% docs int_employment_terms__team_id %}
Team ID
{% enddocs %}

{% docs int_employment_terms__compensation_currency %}
Currency chosen by the contract in the term of employment to receive the money
{% enddocs %}

{% docs int_employment_terms__work_statement_id %}
Reference to public.workStatements data source
{% enddocs %}

{% docs int_employment_terms__annualized_compensation_estimated %}
Estimated annual gross compensation, based on compensation and salary scale. For conversion, a year has approximately 52,143 weeks, 12 months and 260 working days. Value in contract payment currency. It is null for HOURLY scale (except for ongoing_time_based IC contract type and hourly EOR) and CUSTOM compensation scale 
{% enddocs %}

{% docs int_employment_terms__payment_cycle_scale %}
Frequency of compensation payments
{% enddocs %}

{% docs int_employment_terms__annualized_compensation_estimated_usd %}
The estimated annual gross compensation in USD. The FX rate used for conversion is the most recent value (current_date). Value in contract payment currency. It is null for HOURLY scale (except for ongoing_time_based IC contract type and hourly EOR) and CUSTOM compensation scale
{% enddocs %}

{% docs int_employment_terms__compensation_rate %}
The compensation rate (gross value) in contract payment currency
{% enddocs %}

{% docs int_employment_terms__compensation_rate_usd %}
The compensation rate (gross value) in USD. The FX rate used for conversion is the most recent value (current_date)
{% enddocs %}

{% docs int_employment_terms__contract_status %}
Contract status from contract model
{% enddocs %}

{% docs int_employment_terms__compensation_scale %}
Contract compensation scale
{% enddocs %}

{% docs int_employment_terms__contract_type %}
Type of contract (payg tasks, time based, etc.) from contract model
{% enddocs %}

{% docs int_employment_terms__contract_type_main %}
Main contract type:
1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
2. EOR
3. GP
4. HRIS
5. PEO
{% enddocs %}

{% docs int_employment_terms__country %}
Contract country
{% enddocs %}

{% docs int_employment_terms__employment_term_status %}
The status of the employment contract. Active means the records refers to the most current employment term, even for an inactive contract
{% enddocs %}

{% docs int_employment_terms__hiring_status %}
Employment hiring status from public.hris_employments data source
{% enddocs %}

{% docs int_employment_terms__is_active_employment_term %}
TRUE if the employment term is ACTIVE
{% enddocs %}

{% docs int_employment_terms__is_hourly_compensation %}
TRUE if the compensation scale is HOURLY
{% enddocs %}

{% docs int_employment_terms__is_missing_contract %}
TRUE if the contract is missing in public.hris_employments data source (source of the active employment term records)
{% enddocs %}

{% docs int_employment_terms__is_primary %}
Indicates if the employment is the primary one
{% enddocs %}

{% docs int_employment_terms__job_title %}
Employment job title
{% enddocs %}

{% docs int_employment_terms__name %}
Employment name 
{% enddocs %}

{% docs int_employment_terms__state %}
Country state (location) of the contract
{% enddocs %}

{% docs int_employment_terms__unique_key %}
Table PK
{% enddocs %}

{% docs int_employment_terms__employment_term_effective_date %}
The first date on which the employment contract takes effect. It is null for HRIS contract type and missing contracts
{% enddocs %}

{% docs int_employment_terms__end_date %}
Date when the employment ends. In case of missing the end date, the expected end date will be stored
{% enddocs %}

{% docs int_employment_terms__start_date %}
Date when the employment starts
{% enddocs %}

{% docs int_employment_terms__expected_end_date %}
Date when the employment is expected to end
{% enddocs %}

{% docs int_employment_terms__actual_end_date %}
Date when the employment ends
{% enddocs %}

{% docs int_employment_terms__scope %}
Employment scope
{% enddocs %}

# int_contract_msa

{% docs int_contract_msa__msa_unique_key %}
Unique key consisting of the Contract ID and its corresponding MSA (Master Service Agreement)
{% enddocs %}

{% docs int_contract_msa__contract_id %}
Contract ID corresponding to the MSA
{% enddocs %}

{% docs int_contract_msa__msa_contract_id %}
ID of the MSA contract. Can be joined to stg_deel_public__contract. Not available for EOR MSA's.
{% enddocs %}

{% docs int_contract_msa__msa_document_id %}
Document ID of the MSA contract. Can be joined to stg_deel_public__supporting_legal_documents. Only available for IC (Shield) and EOR MSA's.
{% enddocs %}

{% docs int_contract_msa__is_offboarding_fee_required %}
Flag (T/F) whether MSA template is either deel_shield_msa or deel_msa_v202208. In both templates, offboarding fees are required.
{% enddocs %}

{% docs int_contract_msa__msa_admin_dash_link %}
URL of MSA contract on Admin.
{% enddocs %}

{% docs int_contract_msa__msa_has_attachment %}
Flag (T/F) whether there is an attachment to the latest MSA.
{% enddocs %}

{% docs int_contract_msa__msa_template_name %}
Name of the MSA template.
{% enddocs %}

{% docs int_contract_msa__msa_type %}
Type of MSA (shield_msa, eor_msa, gp_client_agreement, or peo_csa)
{% enddocs %}

{% docs int_contract_msa__msa_client_signed_at %}
Timestamp when the MSA was signed by client.
{% enddocs %}

{% docs int_contract_msa__msa_created_at %}
Timestamp when MSA was created
{% enddocs %}

{% docs int_contract_msa__msa_deel_signed_at %}
Timestamp when MSA was signed by Deel.
{% enddocs %}

{% docs int_contract_msa__msa_effective_date %}
Timestamp when the latest MSA is effective from.
{% enddocs %}

{% docs int_contract_msa__msa_updated_at %}
Timestamp when MSA was last updated
{% enddocs %}

# int_fake_contract_flags

{% docs int_fake_contract_flags__contains_example %}
Flag indicating if any important contract fields contain the substring "example"
{% enddocs %}

{% docs int_fake_contract_flags__contains_fake %}
Flag indicating if any important contract fields contain the substring "fake"
{% enddocs %}

{% docs int_fake_contract_flags__contains_sample %}
Flag indicating if any important contract fields contain the substring "sample"
{% enddocs %}

{% docs int_fake_contract_flags__contains_tbc %}
Flag indicating if any important contract fields contain the substring "TBC"
{% enddocs %}

{% docs int_fake_contract_flags__contains_tbd %}
Flag indicating if any important contract fields contain the substring "TBD"
{% enddocs %}

{% docs int_fake_contract_flags__contains_test %}
Flag indicating if any important contract fields contain the substring "test"
{% enddocs %}

{% docs int_fake_contract_flags__employee_address %}
Consolidated address of contract
{% enddocs %}

{% docs int_fake_contract_flags__is_manually_reviewed_fake_contract %}
Flag indicating if contract has been flagged as fake upon manual review.
{% enddocs %}

{% docs int_fake_contract_flags__is_probable_fake_contract %}
Flag indicating if contract is probably fake based on having hit one of the hard-coded rules
(i.e. containing at least one of the substrings "test", "TBD", "TBC", "sample", "example", "fake")
{% enddocs %}

{% docs int_fake_contract_flags__job_title %}
Consolidated job title of contract
{% enddocs %}

{% docs int_fake_contract_flags__quote %}
Name of quote pdf provided
{% enddocs %}

{% docs int_fake_contract_flags__quote_rejection_reason %}
Quote rejection reason of EOR contract
{% enddocs %}

{% docs int_fake_contract_flags__scope %}
Consolidated job scope of contract
{% enddocs %}

{% docs int_fake_contract_flags__worker_email %}
Consolidated email of employee
{% enddocs %}

{% docs int_fake_contract_flags__worker_name %}
Consolidated full name of employee
{% enddocs %}

{% docs int_fake_contract_flags__is_fully_countersigned %}
Flag indicating if contract has been signed by both contractor and client sides.
{% enddocs %}

# int_eor_contract_mapping 

{% docs int_eor_contract_mapping__eor_employee_contract_id %}
Contract ID of EOR Employee contract. Can be joined to public.contract where contract_type = 'employee'
{% enddocs %}

{% docs int_eor_contract_mapping__eor_employee_contract_oid %}
Contract OID of EOR Employee contract.
{% enddocs %}

{% docs int_eor_contract_mapping__eor_employee_contract_admin_dash_link %}
Link to admin platform for EOR Employee contract.
{% enddocs %}

{% docs int_eor_contract_mapping__eor_signature_on_ea %}
Signature of EOR (usually Deel) on Employment Agreement (EA)
{% enddocs %}

{% docs int_eor_contract_mapping__eor_signature_on_sow %}
Signature of EOR (usually Deel) on Statement of Work (SOW)
{% enddocs %}

{% docs int_eor_contract_mapping__time_to_countersign_eor_ea %}
Time for EOR (usually Deel) to countersign Employment Agreement (EA)
{% enddocs %}

{% docs int_eor_contract_mapping__eor_signed_sow_at %}
Timestamp when EOR (usually Deel) signed Statement of Work (SOW)
{% enddocs %}

{% docs int_eor_contract_mapping__eor_signed_ea_at %}
Timestamp when EOR (usually Deel) signed Employment Agreement (EA)
{% enddocs %}

# int_contract_gibberish_scores 

{% docs int_contract_gibberish_scores__gibberish_score_address %}
Probability of contract address being gibberish, outputted by a Machine Learning model.
{% enddocs %}

{% docs int_contract_gibberish_scores__gibberish_score_email %}
Probability of contract email being gibberish, outputted by a Machine Learning model.
{% enddocs %}

{% docs int_contract_gibberish_scores__gibberish_score_job_title %}
Probability of contract job title being gibberish, outputted by a Machine Learning model.
{% enddocs %}

{% docs int_contract_gibberish_scores__gibberish_score_name %}
Probability of contract name being gibberish, outputted by a Machine Learning model.
{% enddocs %}

{% docs int_contract_gibberish_scores__gibberish_score_scope %}
Probability of contract job scope being gibberish, outputted by a Machine Learning model.
{% enddocs %}

{% docs int_contract_gibberish_scores__saved_at %}
Timestamp when gibberish scores were generated by the Machine Learning model.
{% enddocs %}

# int_contract_payment_aggregates

{% docs int_contract_payment_aggregates__contract_id %}
References public.contract.id
{% enddocs %}

{% docs int_contract_payment_aggregates__contract_oid %}
Public id for contracts
{% enddocs %}

{% docs int_contract_payment_aggregates__contract_type_main %}
Main contract type:
1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
2. EOR
3. GP
4. HRIS
5. PEO
6. CMOD
{% enddocs %}

{% docs int_contract_payment_aggregates__latest_hourly_report_status %}
Status of the last hourly report. Only for EOR and IC contracts
{% enddocs %}

{% docs int_contract_payment_aggregates__latest_hourly_report_type %}
Type of the last hourly report. Only for EOR and IC contracts. It describes what the report is about, eg work, expense, fee, etc... 
{% enddocs %}

{% docs int_contract_payment_aggregates__new_or_renewal_payment %}
Status of the last hourly report. Only for EOR and IC contracts
{% enddocs %}

{% docs int_contract_payment_aggregates__paid_work_last_complete_month_amount_usd %}
Amount in USD paid in the last completed month to the worker
{% enddocs %}

{% docs int_contract_payment_aggregates__payment_cycle_status %}
Status of the last payment cycle. Only for EOR and IC contracts
{% enddocs %}

{% docs int_contract_payment_aggregates__first_payment_at %}
Date of the first invoice payment to the contract
{% enddocs %}

{% docs int_contract_payment_aggregates__last_payment_at %}
Date of the last invoice payment to the contract
{% enddocs %}

{% docs int_contract_payment_aggregates__latest_hourly_report_reported_at %}
Report date of the last hourly report. Only for EOR and IC contracts
{% enddocs %}

{% docs int_contract_payment_aggregates__next_payment_due_at %}
Next payment date for workers. It is an expected date and will not necessarily be the actual date of payment
{% enddocs %}

