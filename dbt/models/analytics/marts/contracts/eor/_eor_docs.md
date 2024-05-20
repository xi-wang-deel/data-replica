### EOR Onboarding Escalations

{% docs deel_eor_experience__onboarding_escalations__escalation_event_id %}
Unique id for each row. Originates from profile_note_id in profile_notes table.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__onboarding_flow_id %}
ID indicating the onboarding flow in which the escalation happened. Can be joined to onboarding_flows tables.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__onboarding_status_id %}
ID indicating the exact onboarding status in which the escalation happened
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__profile_id %}
ID for the employee profile.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__escalation_reporter_id %}
Person who left the escalation note - can be joined to dim_user table and is compatible with other contract types.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__leading_event_id %}
ID indicating the event wherein the onboarding flow entered the onboarding_status_id.
Can be joined to fact_eor_employee_onboarding_logs.unique_key.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__resolution_event_id %}
ID indicating the event wherein the onboarding flow exited the status in which the escalation happened.
Can be joined to fact_eor_employee_onboarding_logs.unique_key.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__resolution_next_status_id %}
ID indicating the status that the onboarding flow entered after the escalation was resolved.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__return_event_id %}
ID indicating the event in which the escalation was returned from HRX to GSC. Originates from profile_note_id in profile_notes table.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__return_reporter_id %}
Person who left the de-escalation note - can be joined to dim_user table and is compatible with other contract types.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__onboarding_status_name %}
Name of the onboarding status in which the escalation happened.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__user_email %}
Employee email address
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__employment_country %}
Employment country
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__escalation_status %}
Status of the escalation. 

VALUES: 

- returned & resolved: De-escalated back from HRX to GSC, and the onboarding flow proceeded past the status it was escalated in.
- returned: De-escalated back from HRX to GSC. The onboarding flow never proceeded past the status it was escalated in.
- resolved: The onboarding flow never proceeded past the status it was escalated in.
- escalated: Still pending; No return nor resolution yet.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__escalation_reporter_email %}
Email address of the person who left the escalation note.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__escalation_reason %}
Text of the note explaining the reason for escalation
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__leading_event_name %}
Human-readable description of the event wherein the onboarding flow entered the status in which it was escalated.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__resolution_event_name %}
Human-readable description of the event wherein the onboarding flow exited the status in which it was escalated.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__return_reporter_email %}
Email address of the person who left the de-escalation note.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__return_reason %}
Email address of the person who left the de-escalation note.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__escalation_timestamp %}
Timestamp when the escalation was raised. Refers to creation date, not modification date.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__leading_event_timestamp %}
Timestamp of the event wherein the onboarding flow entered the status in which it was escalated.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__resolution_timestamp %}
Timestamp of the event wherein the onboarding flow exited the status in which it was escalated.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__return_timestamp %}
Timestamp of the event wherein the escalation was returned from HRX to GSC.
{% enddocs %}

## EOR Termination Flows

{% docs eor_termination_flows__deposit_refund_step__sent_at %}
Time when we send the deposit refund back to the client
{% enddocs %}

## EOR Contracts


{% docs dim_eor_contracts__active_eor_sow_id %}
ID of an active SOW (foreign key to fact_eor_sow table).
{% enddocs %}

{% docs dim_eor_contracts__client_legal_entity_id %}
Client legal entity ID
{% enddocs %}

{% docs dim_eor_contracts__contract_id %}
Numerical contract ID from Deel platform
{% enddocs %}

{% docs dim_eor_contracts__contract_oid %}
Hashed ID for the contract, used on Deel Platform.
{% enddocs %}

{% docs dim_eor_contracts__country_data_version_id %}
ID representing the version of country-specific data for the contract.
{% enddocs %}

{% docs dim_eor_contracts__employee_contract_id %}
Link to contracts table for contract between entity and employee
{% enddocs %}

{% docs dim_eor_contracts__employee_contract_oid %}
Hashed ID for the employee's contract, used on Deel Platform.
{% enddocs %}

{% docs dim_eor_contracts__employee_personal_id %}
Employee identification number
{% enddocs %}

{% docs dim_eor_contracts__employee_profile_id %}
Link to profile table
{% enddocs %}

{% docs dim_eor_contracts__employee_selected_health_plan_id %}
ID of the health plan selected by an employee.
{% enddocs %}

{% docs dim_eor_contracts__eor_contract_id %}
Primary key for EOR contract
{% enddocs %}

{% docs dim_eor_contracts__eor_id %}
Link to EORs table
{% enddocs %}

{% docs dim_eor_contracts__health_insurance_amount_paid %}
Standard monthly total cost of premium in local currency for health insurance.
{% enddocs %}

{% docs dim_eor_contracts__health_plan_id %}
Link to health plan table
{% enddocs %}

{% docs dim_eor_contracts__is_final_invoice_paid %}
Flag indicating whether the final invoice is paid.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_onboarding_id %}
ID representing the onboarding process associated with the contract.
{% enddocs %}

{% docs dim_eor_contracts__organization_id %}
ID representing the organization associated with the contract.
{% enddocs %}

{% docs dim_eor_contracts__refund_client_method_id %}
ID of a deposit refund method selected by a client.
{% enddocs %}

{% docs dim_eor_contracts__severance_accrual_amount_paid %}
Amount paid for severance accrual.
{% enddocs %}

{% docs dim_eor_contracts__sow_client_template_id %}
ID representing the client template associated with the SOW.
{% enddocs %}

{% docs dim_eor_contracts__sow_employee_template_id %}
ID representing the employee template associated with the SOW.
{% enddocs %}

{% docs dim_eor_contracts__sow_eor_contract_id %}
ID representing the EOR contract associated with the SOW.
{% enddocs %}

{% docs dim_eor_contracts__sow_eor_sow_id %}
ID representing the EOR SOW associated with the contract.
{% enddocs %}

{% docs dim_eor_contracts__sow_previous_active_eorsow_id %}
ID representing the previous active EOR SOW associated with the contract.
{% enddocs %}

{% docs dim_eor_contracts__sow_seniority_id %}
ID representing the seniority associated with the SOW.
{% enddocs %}

{% docs dim_eor_contracts__termination_ex_assignee_id %}
ID representing the assignee in case of termination.
{% enddocs %}

{% docs dim_eor_contracts__termination_old_termination_id %}
ID representing the old termination associated with the contract.
{% enddocs %}

{% docs dim_eor_contracts__termination_requester_id %}
ID representing the requester in case of termination.
{% enddocs %}

{% docs dim_eor_contracts__termination_resignation_template_id %}
ID representing the resignation template associated with the termination.
{% enddocs %}

{% docs dim_eor_contracts__termination_termination_id %}
ID representing the termination associated with the contract.
{% enddocs %}

{% docs dim_eor_contracts__termination_xstate_template_id %}
ID representing the state template associated with the termination.
{% enddocs %}

{% docs dim_eor_contracts__total_acrrual_deposit_paid %}
Total amount of accrual deposits paid in local currency.
{% enddocs %}

{% docs dim_eor_contracts__total_deposit_paid %}
Total amount of deposits paid in local currency.
{% enddocs %}

{% docs dim_eor_contracts__annual_variable_compensation %}
Annual variable compensation in local currency from compensation details section.
{% enddocs %}

{% docs dim_eor_contracts__bank_info_payload %}
JSON with all bank details info - you can find it in table format in dim_employee_bank_info.
{% enddocs %}

{% docs dim_eor_contracts__cancellation_message %}
A detailed reasoning (free text) behind contract onboarding cancellation.
{% enddocs %}

{% docs dim_eor_contracts__cancellation_reason %}
A broad reason for contract onboarding cancellation.
{% enddocs %}

{% docs dim_eor_contracts__contract_admin_dash_link %}
Link to the contract on the admin dashboard.
{% enddocs %}

{% docs dim_eor_contracts__count_deposits %}
Count of total deposits associated with the contract.
{% enddocs %}

{% docs dim_eor_contracts__created_date_category %}
Date category when the contract was created.
{% enddocs %}

{% docs dim_eor_contracts__currency %}
Payment currency of the contract
{% enddocs %}

{% docs dim_eor_contracts__current_tags %}
List of current tags associated with the contract.
{% enddocs %}

{% docs dim_eor_contracts__deel_region %}
Deel region where the contract is active.
{% enddocs %}

{% docs dim_eor_contracts__deposit_months %}
Months of salary held as deposit
{% enddocs %}

{% docs dim_eor_contracts__ea_request_changes_reason %}
Reason for changes requested in EA details.
{% enddocs %}

{% docs dim_eor_contracts__employee_address %}
Employee full address
{% enddocs %}

{% docs dim_eor_contracts__employee_contract_admin_dash_link %}
Link to the employee's contract on the admin dashboard.
{% enddocs %}

{% docs dim_eor_contracts__employee_email %}
Employee email
{% enddocs %}

{% docs dim_eor_contracts__employee_legal_name %}
Employee full name
{% enddocs %}

{% docs dim_eor_contracts__employee_nationality %}
Employee nationality
{% enddocs %}

{% docs dim_eor_contracts__employee_qualification %}
Employee's qualification or job role (employee or manager)
{% enddocs %}

{% docs dim_eor_contracts__employer_cost %}
Total employer cost
{% enddocs %}

{% docs dim_eor_contracts__employment_country %}
Country of employment
{% enddocs %}

{% docs dim_eor_contracts__employment_country_name %}
Name of the country of employment
{% enddocs %}

{% docs dim_eor_contracts__employment_state %}
State of employment
{% enddocs %}

{% docs dim_eor_contracts__employment_type %}
Part or full time
{% enddocs %}

{% docs dim_eor_contracts__end_of_probation_period %}
Date indicating the end of the probation period.
{% enddocs %}

{% docs dim_eor_contracts__ending_additional_info %}
Additional information provided at the contract ending.
{% enddocs %}

{% docs dim_eor_contracts__ending_approval_status %}
Status indicating approval at the contract ending.
{% enddocs %}

{% docs dim_eor_contracts__ending_info_reason %}
Reason provided for the contract ending.
{% enddocs %}

{% docs dim_eor_contracts__ending_type %}
Type of ending for the contract.
{% enddocs %}

{% docs dim_eor_contracts__eor_management_commission %}
Management commission in local currency for EOR.
{% enddocs %}

{% docs dim_eor_contracts__eor_type %}
Type of EOR (Employer of Record).
{% enddocs %}

{% docs dim_eor_contracts__exclusivity_end %}
End date of exclusivity with Deel (1 free employee for a year), if applicable
{% enddocs %}

{% docs dim_eor_contracts__first_month_employer_cost %}
Initial cost to the client for the first month.
{% enddocs %}

{% docs dim_eor_contracts__first_month_salary %}
Initial salary amount for the first month.
{% enddocs %}

{% docs dim_eor_contracts__first_rejection_message %}
Message associated with the first rejection.
{% enddocs %}

{% docs dim_eor_contracts__first_rejection_reason %}
Reason for the first rejection.
{% enddocs %}

{% docs dim_eor_contracts__first_rejection_type %}
Type of the first rejection.
{% enddocs %}

{% docs dim_eor_contracts__first_time_healthcare_enrolled %}
Date when healthcare was first enrolled for the employee.
{% enddocs %}

{% docs dim_eor_contracts__first_time_healthcare_offered %}
Date when healthcare was first offered to the employee.
{% enddocs %}

{% docs dim_eor_contracts__has_adjs_to_approve %}
Flag indicating whether there are adjustments to approve.
{% enddocs %}

{% docs dim_eor_contracts__has_fixed_adjustment_from_quote_flow %}
Flag indicating whether there is a fixed adjustment from the quote flow.
{% enddocs %}

{% docs dim_eor_contracts__has_mobility_management_fee_revenue %}
Flag indicating whether there is mobility management fee revenue.
{% enddocs %}

{% docs dim_eor_contracts__has_mobility_management_fee_subscription %}
Flag indicating whether there is a subscription to mobility management fee.
{% enddocs %}

{% docs dim_eor_contracts__has_mobility_revenue %}
Flag indicating whether there is mobility revenue.
{% enddocs %}

{% docs dim_eor_contracts__has_onboarding_details %}
Flag indicating whether there are onboarding details.
{% enddocs %}

{% docs dim_eor_contracts__has_probation_period %}
Flag indicating whether there is a probation period.
{% enddocs %}

{% docs dim_eor_contracts__has_redline_request %}
Flag indicating whether there is a redline request.
{% enddocs %}

{% docs dim_eor_contracts__has_signing_bonus %}
Flag indicating whether there is a signing bonus.
{% enddocs %}

{% docs dim_eor_contracts__has_termination_details %}
Flag indicating whether there are termination details.
{% enddocs %}

{% docs dim_eor_contracts__has_variable_compensation %}
Flag indicating whether there is variable compensation.
{% enddocs %}

{% docs dim_eor_contracts__has_work_visa %}
Does the employee have a work visa.
{% enddocs %}

{% docs dim_eor_contracts__health_allowance %}
Health allowance in local currency.
{% enddocs %}

{% docs dim_eor_contracts__health_allowance_realized %}
Realized health allowance in local currency.
{% enddocs %}

{% docs dim_eor_contracts__health_benefit %}
Cost of health benefit in contract currency
{% enddocs %}

{% docs dim_eor_contracts__health_insurance_amount_realized %}
Realized amount for health insurance in local currency.
{% enddocs %}

{% docs dim_eor_contracts__health_insurance_offer_status %}
Status indicating the offer of health insurance.
{% enddocs %}

{% docs dim_eor_contracts__health_insurance_plan_status %}
Status indicating the plan of health insurance.
{% enddocs %}

{% docs dim_eor_contracts__health_insurance_registration_number %}
Registration number for health insurance.
{% enddocs %}

{% docs dim_eor_contracts__health_setting_cover_all %}
Flag indicating whether health settings cover all.
{% enddocs %}

{% docs dim_eor_contracts__health_setting_cover_dependents %}
Flag indicating whether health settings cover dependents.
{% enddocs %}

{% docs dim_eor_contracts__health_settings %}
Details of health settings.
{% enddocs %}

{% docs dim_eor_contracts__holidays_type %}
Holidays per year (text)
{% enddocs %}

{% docs dim_eor_contracts__invoice_updated_after_15th %}
Flag indicating if the invoice was updated after the 15th of the month
{% enddocs %}

{% docs dim_eor_contracts__invoice_updated_after_25th %}
Flag indicating if the invoice was updated after the 25th of the month
{% enddocs %}

{% docs dim_eor_contracts__is_active_now %}
Flag indicating if the contract is currently active
{% enddocs %}

{% docs dim_eor_contracts__is_active_payroll %}
Flag indicating if the contract is eligible for active payroll processing
{% enddocs %}

{% docs dim_eor_contracts__is_auto_quote_validation_passed %}
Flag indicating if automatic quote validation is passed
{% enddocs %}

{% docs dim_eor_contracts__is_deel_covered_country %}
Flag indicating if the country is covered by Deel
{% enddocs %}

{% docs dim_eor_contracts__is_definite_contract %}
Flag indicating if the contract has a definite duration
{% enddocs %}

{% docs dim_eor_contracts__is_ea_review_enabled %}
Flag indicating if EA (Employee Agreement) review is enabled
{% enddocs %}

{% docs dim_eor_contracts__is_ea_wet_ink_signature_required %}
Flag indicating if a wet ink signature is required for EA (Employee Agreement)
{% enddocs %}

{% docs dim_eor_contracts__is_employee_onboarding_delayed %}
Flag indicating if employee onboarding is delayed
{% enddocs %}

{% docs dim_eor_contracts__is_ex_onhold %}
Flag indicating if the contract is on hold
{% enddocs %}

{% docs dim_eor_contracts__is_fully_countersigned %}
Flag indicating if the contract is fully countersigned
{% enddocs %}

{% docs dim_eor_contracts__is_fx_contract %}
Flag indicating if the contract involves foreign exchange (FX)
{% enddocs %}

{% docs dim_eor_contracts__is_fx_currency_allowed %}
Flag indicating if the contract allows foreign currency
{% enddocs %}

{% docs dim_eor_contracts__is_internal %}
Is it EOR for hiring internal Deel employees?
{% enddocs %}

{% docs dim_eor_contracts__is_offboarding_fee_required %}
Flag indicating if offboarding fee is required
{% enddocs %}

{% docs dim_eor_contracts__is_payroll_eligible %}
Flag indicating if the contract is eligible for payroll
{% enddocs %}

{% docs dim_eor_contracts__is_tenure_shorter_than_6_months %}
Flag indicating if the tenure is shorter than 6 months
{% enddocs %}

{% docs dim_eor_contracts__job_title %}
Job title
{% enddocs %}

{% docs dim_eor_contracts__management_fee %}
Management fee in contract currency
{% enddocs %}

{% docs dim_eor_contracts__management_fee_usd %}
Management fee in USD
{% enddocs %}

{% docs dim_eor_contracts__msa_has_attachment %}
Flag indicating if the Master Service Agreement (MSA) has an attachment
{% enddocs %}

{% docs dim_eor_contracts__msa_template_name %}
Name of the MSA template
{% enddocs %}

{% docs dim_eor_contracts__number_of_dependents_on_plan %}
Number of dependents covered in the plan
{% enddocs %}

{% docs dim_eor_contracts__onboarding_active_compliance_docs_status %}
Current status of compliance_docs check during active onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_active_duration_business_hours_since_employee_provided_compliance_docs_last_attempt %}
Duration in business hours since the employee's last attempt to provide compliance docs during active onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_active_duration_business_hours_since_employee_provided_mising_data_last_attempt %}
Duration in business hours since the employee's last attempt to provide missing data during active onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_active_duration_business_hours_since_employee_updated_employment_info_last_attempt %}
Duration in business hours since the employee's last attempt to update employment info during active onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_active_duration_business_hours_since_employee_updated_payroll_info_last_attempt %}
Duration in business hours since the employee's last attempt to update payroll info during active onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_active_duration_business_hours_since_oldest_event_actionable_by_deel %}
Duration in business hours since the oldest event actionable by Deel during active onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_active_duration_hours_since_employee_provided_compliance_docs_last_attempt %}
Duration in hours since the employee's last attempt to provide compliance docs during active onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_active_duration_hours_since_employee_provided_mising_data_last_attempt %}
Duration in hours since the employee's last attempt to provide missing data during active onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_active_duration_hours_since_employee_updated_employment_info_last_attempt %}
Duration in hours since the employee's last attempt to update employment info during active onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_active_duration_hours_since_employee_updated_payroll_info_last_attempt %}
Duration in hours since the employee's last attempt to update payroll info during active onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_active_duration_hours_since_oldest_event_actionable_by_deel %}
Duration in hours since the oldest event actionable by Deel during active onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_active_employee_provided_compliance_docs_timestamp_last_attempt %}
Timestamp of the employee's last attempt to provide compliance docs during active onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_active_employee_provided_mising_data_timestamp_last_attempt %}
Timestamp of the employee's last attempt to provide missing data during active onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_active_employee_updated_employment_info_timestamp_last_attempt %}
Timestamp of the employee's last attempt to update employment info during active onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_active_employee_updated_payroll_info_timestamp_last_attempt %}
Timestamp of the employee's last attempt to update payroll info during active onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_active_employment_info_update_status %}
Status of employment info update during active onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_active_ex_approved_compliance_docs_timestamp_last_attempt %}
Timestamp of the final EX approval of compliance docs during active onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_active_ex_approved_employment_info_timestamp_last_attempt %}
Timestamp of the final EX approval of employment info during active onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_active_ex_approved_mising_data_timestamp_last_attempt %}
Timestamp of the final EX approval of missing data during active onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_active_ex_approved_payroll_info_timestamp_last_attempt %}
Timestamp of the final EX approval of payroll info during active onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_active_missing_onboarding_data_status %}
Status of missing onboarding data during active onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_active_payroll_info_update_status %}
Status of payroll info update during active onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_aged_or_expired_category %}
Category indicating whether onboarding is aged or expired.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_all_docs_approved_waiting_for_ea_countersign_timestamp %}
Timestamp indicating when all documents were approved, waiting for EA countersign during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_awaiting_countersign_affiliate_status %}
Status of awaiting countersign affiliate step during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_awaiting_countersign_bank_details_status %}
Status of awaiting countersign bank details step during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_awaiting_countersign_deposit_status %}
Status of awaiting countersign deposit step during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_cancellation_actioner_email %}
Actioner email who cancelled the onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_cancellation_actioner_type %}
Type of actioner who cancelled the onboarding - internal or external.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_cancelled_timestamp %}
Timestamp when the onboarding was cancelled.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_current_step %}
Currently active step during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_deel_countersigned_ea_timestamp %}
Timestamp when Deel countersigned EA during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_deposit_marked_as_paid_timestamp %}
Timestamp when the deposit was marked as paid in Employee Manager during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_duration_business_hours_since_awaiting_to_send_employee_agreement_last_attempt %}
Duration in business hours since the last attempt to send employee agreement during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_duration_business_hours_since_employee_provided_additional_info_last_attempt %}
Duration in business hours since the last attempt by the employee to provide additional info during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_duration_business_hours_since_employee_provided_compliance_docs_last_attempt %}
Duration in business hours since the last attempt by the employee to provide compliance docs during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_duration_business_hours_since_employee_provided_payroll_compliance_details_last_attempt %}
Duration in business hours since the last attempt by the employee to provide payroll compliance details during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_duration_business_hours_since_employee_provided_work_eligibility_details_last_attempt %}
Duration in business hours since the last attempt by the employee to provide work eligibility details during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_duration_business_hours_since_last_onboarding_update %}
Duration in business hours since the last update during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_duration_business_hours_since_oldest_event_actionable_by_deel %}
Duration in business hours since the oldest event actionable by Deel during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_duration_hours_since_additional_info_rejected %}
Duration in hours since the additional info was rejected during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_duration_hours_since_awaiting_additional_info_submit %}
Duration in hours since awaiting additional info submission during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_duration_hours_since_awaiting_compliance_docs_submit %}
Duration in hours since awaiting compliance docs submission during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_duration_hours_since_awaiting_payroll_and_compliance_details_submit %}
Duration in hours since awaiting payroll and compliance details submission during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_duration_hours_since_awaiting_to_send_employee_agreement_last_attempt %}
Duration in hours since the last attempt to send employee agreement during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_duration_hours_since_awaiting_work_eligibility_submit %}
Duration in hours since awaiting work eligibility submission during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_duration_hours_since_compliance_docs_rejected %}
Duration in hours since compliance docs were rejected during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_duration_hours_since_ea_signing_paused %}
Duration in hours since EA signing was paused during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_duration_hours_since_employee_provided_additional_info_last_attempt %}
Duration in hours since the last attempt by the employee to provide additional info during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_duration_hours_since_employee_provided_compliance_docs_last_attempt %}
Duration in hours since the last attempt by the employee to provide compliance docs during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_duration_hours_since_employee_provided_payroll_compliance_details_last_attempt %}
Duration in hours since the last attempt by the employee to provide payroll compliance details during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_duration_hours_since_employee_provided_work_eligibility_details_last_attempt %}
Duration in hours since the last attempt by the employee to provide work eligibility details during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_duration_hours_since_ex_sent_ea_last_attempt %}
Duration in hours since the last attempt to send EA by the EX agent during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_duration_hours_since_last_onboarding_update %}
Duration in hours since the last update during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_duration_hours_since_payroll_and_compliance_details_rejected %}
Duration in hours since payroll and compliance details were rejected during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_duration_hours_since_welcome_email_sent %}
Duration in hours since the welcome email was sent during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_duration_hours_since_work_eligibility_put_onhold %}
Duration in hours since work eligibility was put on hold during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_duration_hours_since_work_eligibility_rejected %}
Duration in hours since work eligibility was rejected during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_ea_signing_paused_reason %}
Reason for EA signing being paused during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_ea_signing_paused_timestamp %}
Timestamp when EA signing was paused during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_employee_clicked_activation_link_timestamp %}
Timestamp when the employee clicked the activation link during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_employee_manager_link %}
Link to the employee manager during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_employee_onboarded_timestamp %}
Timestamp when the employee was successfully onboarded.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_employee_provided_additional_info_timestamp_first_attempt %}
Timestamp of the employee's first attempt to provide additional info during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_employee_provided_additional_info_timestamp_last_attempt %}
Timestamp of the employee's last attempt to provide additional info during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_employee_provided_bank_details_timestamp_first_attempt %}
Timestamp of the employee's first attempt to provide bank details during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_employee_provided_bank_details_timestamp_last_attempt %}
Timestamp of the employee's last attempt to provide bank details during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_employee_provided_compliance_docs_timestamp_first_attempt %}
Timestamp of the employee's first attempt to provide compliance docs during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_employee_provided_compliance_docs_timestamp_last_attempt %}
Timestamp of the employee's last attempt to provide compliance docs during onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_employee_provided_payroll_compliance_details_timestamp_first_attempt %}
Timestamp from onboarding logs - first time employee provided payroll compliance details.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_employee_provided_payroll_compliance_details_timestamp_last_attempt %}
Timestamp from onboarding logs - last time employee provided payroll compliance details.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_employee_provided_work_eligibility_details_timestamp_first_attempt %}
Timestamp from onboarding logs - first time employee provided work eligibility details.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_employee_provided_work_eligibility_details_timestamp_last_attempt %}
Timestamp from onboarding logs - last time employee provided work eligibility details.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_employee_signed_ea_timestamp %}
Timestamp from onboarding logs - EA was signed by employee.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_ex_approved_additonal_info_timestamp %}
Timestamp from onboarding logs - final EX approval of additional info.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_ex_approved_compliance_docs_timestamp %}
Timestamp from onboarding logs - final EX approval of compliance docs.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_ex_approved_payroll_compliance_details_timestamp %}
Timestamp from onboarding logs - final EX approval of payroll compliance details.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_ex_approved_work_eligibility_details_timestamp %}
Timestamp from onboarding logs - final EX approval of work eligibility details.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_ex_rejected_additonal_info_timestamp %}
Timestamp from onboarding logs - final EX rejection of additional info.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_ex_rejected_compliance_docs_timestamp %}
Timestamp from onboarding logs - final EX rejection of compliance docs.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_ex_rejected_payroll_compliance_details_timestamp %}
Timestamp from onboarding logs - final EX rejection of payroll compliance details.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_ex_rejected_work_eligibility_details_timestamp %}
Timestamp from onboarding logs - final EX rejection of work eligibility details.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_ex_sent_ea_timestamp_first_attempt %}
Timestamp from onboarding logs - first time EA was sent by EX agent.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_ex_sent_ea_timestamp_last_attempt %}
Timestamp from onboarding logs - last time EA was sent by EX agent.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_has_additional_info_provided %}
T/F - Indicates if additional info has been provided by the employee.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_has_compliance_docs_provided %}
T/F - Indicates if compliance docs have been provided by the employee.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_has_more_than_one_employee_agreement_sent %}
T/F - Indicates if more than one employee agreement has been sent.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_has_payroll_and_compliance_details_provided %}
T/F - Indicates if payroll and compliance details have been provided by the employee.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_has_work_eligibility_provided %}
T/F - Indicates if work eligibility details have been provided by the employee.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_invited_employee_email %}
Email address to which onboarding was sent to invite the employee.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_is_actionable_by_deel %}
T/F - Indicates if the onboarding is actionable by Deel.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_is_active_actionable_by_deel %}
T/F - Indicates if the active onboarding is actionable by Deel.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_is_aged_or_expired %}
T/F - Indicates if the onboarding is aged or expired.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_is_cancelled %}
T/F - Indicates if the onboarding is cancelled.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_is_completed %}
T/F - Indicates if the onboarding is completed.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_is_ea_countersigned %}
T/F - Indicates if the EA in onboarding is countersigned.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_is_ea_signed_by_employee %}
T/F - Indicates if the EA in onboarding is signed by the employee.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_last_actioner_email %}
Email of the last actioner in onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_number_of_additional_details_rejections %}
Count of rejections in additional details in onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_number_of_compliance_docs_rejections %}
Count of rejections in compliance docs in onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_number_of_employee_agreements_sent %}
Count of employee agreements sent in onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_number_of_payroll_details_rejections %}
Count of rejections in payroll details in onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_number_of_total_rejections %}
Total count of rejections in onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_number_of_work_eligibility_rejections %}
Count of rejections in work eligibility in onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_onboarding_checklist_items_done %}
Number of checklist items done in onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_onboarding_compliance_docs_status %}
Current status of compliance docs check in onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_onboarding_duration_business_days %}
Duration of onboarding in business days.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_onboarding_duration_days %}
Total duration of onboarding in days.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_onboarding_ea_additional_details_status %}
Current status of EA additional details in onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_onboarding_ea_general_status %}
Current status of EA general details in onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_onboarding_ea_signing_status %}
Current status of EA signing in onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_onboarding_payroll_and_compliance_details_status %}
Current status of payroll and compliance details in onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_onboarding_work_eligibility_status %}
Current status of work eligibility in onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_work_eligibility_data_issue_key %}
Key associated with the work eligibility data issue in onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_work_eligibility_data_issue_url %}
URL associated with the work eligibility data issue in onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_work_eligibility_data_onhold_description %}
Description of why work eligibility data is on hold in onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_work_eligibility_data_onhold_reason %}
Reason for putting work eligibility data on hold in onboarding.
{% enddocs %}

{% docs dim_eor_contracts__onboarding_work_eligibility_put_onhold_timestamp %}
Timestamp when work eligibility data was put on hold in onboarding.
{% enddocs %}

{% docs dim_eor_contracts__organization_name %}
Name of the organization
{% enddocs %}

{% docs dim_eor_contracts__organization_type %}
Type of organization
{% enddocs %}

{% docs dim_eor_contracts__pay_day %}
Day of the month on which payment is made
{% enddocs %}

{% docs dim_eor_contracts__probation_period %}
Flag indicating if there is a probation period
{% enddocs %}

{% docs dim_eor_contracts__is_hourly %}
Indicates if the contract is paid on an hourly basis
{% enddocs %}

{% docs dim_eor_contracts__probation_period_type %}
Length of probation (text)
{% enddocs %}

{% docs dim_eor_contracts__proof_of_work_status %}
Proof of work status
{% enddocs %}

{% docs dim_eor_contracts__quote %}
Name of quote PDF provided
{% enddocs %}

{% docs dim_eor_contracts__quote_rejection_reason %}
Reason for rejecting the quote
{% enddocs %}

{% docs dim_eor_contracts__redline_request_count %}
Count of redline requests
{% enddocs %}

{% docs dim_eor_contracts__is_registered_by_icp %}
Flag indicating if registered by ICP (In-country Partner)
{% enddocs %}

{% docs dim_eor_contracts__salary %}
Annual salary in contract currency
{% enddocs %}

{% docs dim_eor_contracts__salary_effective_timezone %}
Timezone of salary effective date
{% enddocs %}

{% docs dim_eor_contracts__salary_usd %}
Salary in USD
{% enddocs %}

{% docs dim_eor_contracts__scope %}
Contract scope
{% enddocs %}

{% docs dim_eor_contracts__severance_accrual_paid_months %}
Months for which severance accrual is paid
{% enddocs %}

{% docs dim_eor_contracts__severance_accrual_status %}
Status of severance accrual
{% enddocs %}

{% docs dim_eor_contracts__severance_accrual_total_amount %}
Total amount of severance accrual
{% enddocs %}

{% docs dim_eor_contracts__severance_accrual_total_months %}
Total months for severance accrual
{% enddocs %}

{% docs dim_eor_contracts__signing_bonus %}
Signing bonus amount
{% enddocs %}

{% docs dim_eor_contracts__signing_bonus_usd %}
Signing bonus amount in USD
{% enddocs %}

{% docs dim_eor_contracts__sow_actioned_by %}
User who performed the last action on the SOW record.
{% enddocs %}

{% docs dim_eor_contracts__sow_actioner_email %}
Email of the user who last performed an action on the SOW record.
{% enddocs %}

{% docs dim_eor_contracts__sow_amended_items %}
JSON column that shows what fields have been modified in the SOW record.
{% enddocs %}

{% docs dim_eor_contracts__sow_amended_items_for_legal_review %}
Column indicating what fields have been modified in a legal amendment of the SOW.
{% enddocs %}

{% docs dim_eor_contracts__sow_amendment_admin_link %}
Link to administration panel for the SOW amendment.
{% enddocs %}

{% docs dim_eor_contracts__sow_amendment_type %}
Type of the SOW record - original or amendment.
{% enddocs %}

{% docs dim_eor_contracts__sow_amendments_order %}
Order number of the SOW record - if other than 1, it means it's an amendment.
{% enddocs %}

{% docs dim_eor_contracts__sow_business_days_since_last_sow_update %}
Number of business days since the last update of the SOW record.
{% enddocs %}

{% docs dim_eor_contracts__sow_business_hours_since_last_sow_update %}
Number of business hours since the last update of the SOW record.
{% enddocs %}

{% docs dim_eor_contracts__sow_client_signature %}
Signature of the client on the SOW record.
{% enddocs %}

{% docs dim_eor_contracts__sow_countersigned_at_or_now %}
Timestamp when the SOW record was countersigned or the current timestamp if not countersigned.
{% enddocs %}

{% docs dim_eor_contracts__sow_created_date_category %}
Date in 'yyyy-mm-dd' format if the contract was created less than 30 days ago, otherwise returns '30 days +'.
{% enddocs %}

{% docs dim_eor_contracts__sow_days_since_last_sow_update %}
Number of days since the last update of the SOW record.
{% enddocs %}

{% docs dim_eor_contracts__sow_deel_processing_time_business_hours %}
Business hours taken for Deel to process the SOW record.
{% enddocs %}

{% docs dim_eor_contracts__sow_deel_processing_time_hours %}
Hours taken for Deel to process the SOW record.
{% enddocs %}

{% docs dim_eor_contracts__sow_document_type %}
Type of document - SOW or EA - that the SOW record represents.
{% enddocs %}

{% docs dim_eor_contracts__sow_employee_signature %}
Signature of the employee on the SOW record.
{% enddocs %}

{% docs dim_eor_contracts__sow_eor_client_signature %}
Signature of EOR (Deel) on the SOW record.
{% enddocs %}

{% docs dim_eor_contracts__sow_eor_employee_signature %}
Signature of EOR (Deel) on the EA amendment.
{% enddocs %}

{% docs dim_eor_contracts__sow_eor_management_fee %}
Monthly management fee amount in local currency for EOR (Deel).
{% enddocs %}

{% docs dim_eor_contracts__sow_eor_management_fee_usd %}
Monthly management fee amount in USD for EOR (Deel).
{% enddocs %}

{% docs dim_eor_contracts__sow_holidays %}
Number of holidays agreed in the SOW record.
{% enddocs %}

{% docs dim_eor_contracts__sow_hours_since_last_sow_update %}
Number of hours since the last update of the SOW record.
{% enddocs %}

{% docs dim_eor_contracts__sow_is_amendment_pre_ea_countersignature %}
T/F - Indicates if the SOW record is an amendment created before EA countersignature.
{% enddocs %}

{% docs dim_eor_contracts__sow_is_created_by_admin %}
T/F - Indicates if the SOW record is created by an administrator.
{% enddocs %}

{% docs dim_eor_contracts__sow_is_ea_countersigned %}
T/F - Indicates if the EA amendment is countersigned.
{% enddocs %}

{% docs dim_eor_contracts__sow_is_initial %}
T/F - Indicates if the SOW record is the original SOW or an amendment.
{% enddocs %}

{% docs dim_eor_contracts__sow_is_last_amendment %}
T/F - Indicates if the SOW record is the last amendment in the contract.
{% enddocs %}

{% docs dim_eor_contracts__sow_is_legal_amendment %}
T/F - Indicates if the SOW record is a legal amendment.
{% enddocs %}

{% docs dim_eor_contracts__sow_notice_period_after_probation %}
Notice period after probation period agreed in the SOW record.
{% enddocs %}

{% docs dim_eor_contracts__sow_notice_period_during_probation %}
Notice period during probation period agreed in the SOW record.
{% enddocs %}

{% docs dim_eor_contracts__sow_notice_period_type %}
Type of notice period agreed in the SOW record.
{% enddocs %}

{% docs dim_eor_contracts__sow_requested_by %}
Name of the user who requested the SOW record.
{% enddocs %}

{% docs dim_eor_contracts__sow_requester_email %}
Email of the user who requested the SOW record.
{% enddocs %}

{% docs dim_eor_contracts__sow_requester_name %}
Name of the user who requested the SOW record.
{% enddocs %}

{% docs dim_eor_contracts__sow_sick_leave_days %}
Number of sick leave days agreed in the SOW record.
{% enddocs %}

{% docs dim_eor_contracts__sow_status %}
Current status of the SOW record.
{% enddocs %}

{% docs dim_eor_contracts__sow_time_amendment_sent_to_client_to_signed_by_client_business_hours %}
Business hours taken for the amendment to be sent to the client and signed by the client.
{% enddocs %}

{% docs dim_eor_contracts__sow_time_amendment_sent_to_client_to_signed_by_client_hours %}
Hours taken for the amendment to be sent to the client and signed by the client.
{% enddocs %}

{% docs dim_eor_contracts__sow_time_amendment_sent_to_employee_to_signed_by_employee_business_hours %}
Business hours taken for the amendment to be sent to the employee and signed by the employee.
{% enddocs %}

{% docs dim_eor_contracts__sow_time_amendment_sent_to_employee_to_signed_by_employee_hours %}
Hours taken for the amendment to be sent to the employee and signed by the employee.
{% enddocs %}

{% docs dim_eor_contracts__sow_total_processing_time_business_hours %}
Total business hours taken for processing the SOW record.
{% enddocs %}

{% docs dim_eor_contracts__sow_total_processing_time_hours %}
Total hours taken for processing the SOW record.
{% enddocs %}

{% docs dim_eor_contracts__sow_work_schedule %}
Working hours agreed in the SOW record.
{% enddocs %}


{% docs dim_eor_contracts__status %}
Current contract status. One of the following values: 

| status                            | definition                                       |
|-----------------------------------|--------------------------------------------------|
| new                               |                                                  |
| under_review                      |                                                  |
| waiting_for_employee_contract     |                                                  |
| waiting_for_client_sign           |                                                  |
| waiting_for_contractor_sign       |                                                  |
| waiting_for_eor_sign              |                                                  |
| waiting_for_employee_sign         |                                                  |
| processing_payment                |                                                  |
| awaiting_deposit_paymen           |                                                  |
| in_progress                       |                                                  |
| rejected                          |                                                  |
| waiting_for_client_payment        |                                                  |
| user_cancelled                    |                                                  |
| cancelled                         |                                                  |
| completed                         |                                                  |
{% enddocs %}

{% docs dim_eor_contracts__step_additional_details %}
Additional details step in the onboarding process
{% enddocs %}

{% docs dim_eor_contracts__step_bank_details %}
Bank details step in the onboarding process
{% enddocs %}

{% docs dim_eor_contracts__step_compliance_docs %}
Compliance documents step in the onboarding process
{% enddocs %}

{% docs dim_eor_contracts__step_deposit %}
Deposit step in the onboarding process
{% enddocs %}

{% docs dim_eor_contracts__step_sexual_harassment_training %}
Sexual harassment training step in the onboarding process
{% enddocs %}

{% docs dim_eor_contracts__step_sign_contract %}
Sign contract step in the onboarding process
{% enddocs %}

{% docs dim_eor_contracts__step_sign_up %}
Sign-up step in the onboarding process
{% enddocs %}

{% docs dim_eor_contracts__step_signing_bonus %}
Signing bonus step in the onboarding process
{% enddocs %}

{% docs dim_eor_contracts__step_verify_your_identity %}
Identity verification step in the onboarding process
{% enddocs %}

{% docs dim_eor_contracts__supports_automatic_quote_generation %}
Flag indicating if automatic quote generation is supported
{% enddocs %}

{% docs dim_eor_contracts__termination_active_step_documents_duration_business_days %}
Duration in business days for active step documents.
{% enddocs %}

{% docs dim_eor_contracts__termination_active_termination_step %}
The currently active termination step.
{% enddocs %}

{% docs dim_eor_contracts__termination_cancelled_by %}
The entity or person who cancelled the termination.
{% enddocs %}

{% docs dim_eor_contracts__termination_csm_review_hours_to_confirmed %}
Hours taken for CSM review step to be confirmed.
{% enddocs %}

{% docs dim_eor_contracts__termination_csm_review_step__status %}
Status of the CSM review step.
{% enddocs %}

{% docs dim_eor_contracts__termination_current_statuses_array %}
Array containing the current statuses of the termination.
{% enddocs %}

{% docs dim_eor_contracts__termination_deposit_hours_to_confirmed %}
Hours taken for deposit step to be confirmed.
{% enddocs %}

{% docs dim_eor_contracts__termination_deposit_refund_step__status %}
Status of the deposit refund step.
{% enddocs %}

{% docs dim_eor_contracts__termination_documents_hours_to_confirmed %}
Hours taken for documents step to be confirmed.
{% enddocs %}

{% docs dim_eor_contracts__termination_documents_step__is_employee_informed %}
Flag indicating whether the employee has been informed about the termination in the documents step.
{% enddocs %}

{% docs dim_eor_contracts__termination_documents_step__status %}
Status of the documents step.
{% enddocs %}

{% docs dim_eor_contracts__termination_employee_experience_processing_time_business_hours %}
Business hours taken for the overall employee termination experience processing.
{% enddocs %}

{% docs dim_eor_contracts__termination_employee_experience_processing_time_hours %}
Total hours taken for the overall employee termination experience processing.
{% enddocs %}

{% docs dim_eor_contracts__termination_end_details_hours_to_confirmed %}
Hours taken for end details step to be confirmed.
{% enddocs %}

{% docs dim_eor_contracts__termination_end_details_step__status %}
Status of the end details step.
{% enddocs %}

{% docs dim_eor_contracts__termination_ex_assignee_email %}
Email address of the EX assignee in the termination.
{% enddocs %}

{% docs dim_eor_contracts__termination_ex_review_hours_to_confirmed %}
Hours taken for EX review step to be confirmed.
{% enddocs %}

{% docs dim_eor_contracts__termination_ex_review_step__is_csm_input_required %}
Flag indicating whether CSM input is required in the EX review step.
{% enddocs %}

{% docs dim_eor_contracts__termination_ex_review_step__is_legal_input_required %}
Flag indicating whether legal input is required in the EX review step.
{% enddocs %}

{% docs dim_eor_contracts__termination_fee_and_adjustments_hours_to_confirmed %}
Hours taken for fee and adjustments step to be confirmed.
{% enddocs %}

{% docs dim_eor_contracts__termination_final_invoice_type %}
Type of the final payment (off cycle or on cycle) in the termination.
{% enddocs %}

{% docs dim_eor_contracts__termination_has_client_provided_consent_to_get_hired %}
Flag indicating whether the client has provided consent for rehiring.
{% enddocs %}

{% docs dim_eor_contracts__has_termination_requested_during_probation_period %}
Flag indicating whether termination was requested during the probation period.
{% enddocs %}

{% docs dim_eor_contracts__termination_hours_from_request_to_unenrollment_confirmed %}
Hours taken from the termination request to unenrollment confirmation.
{% enddocs %}

{% docs dim_eor_contracts__termination_hrx_actionable_step %}
HRX actionable step in the termination.
{% enddocs %}

{% docs dim_eor_contracts__termination_is_addressable %}
Flag indicating whether the termination is addressable.
{% enddocs %}

{% docs dim_eor_contracts__is_termination_completed %}
Flag indicating whether the termination process is completed.
{% enddocs %}

{% docs dim_eor_contracts__is_termination_in_progress %}
Flag indicating whether the termination process is in progress.
{% enddocs %}

{% docs dim_eor_contracts__termination_is_migrated %}
Flag indicating whether the termination record is migrated from a previous termination flow.
{% enddocs %}

{% docs dim_eor_contracts__termination_is_sensitive %}
Flag indicating whether the termination is set as sensitive.
{% enddocs %}

{% docs dim_eor_contracts__termination_last_confirmed_step %}
The last step in the termination process that was confirmed.
{% enddocs %}

{% docs dim_eor_contracts__termination_legal_fee_amount %}
The amount of legal fee in the termination.
{% enddocs %}

{% docs dim_eor_contracts__termination_legal_fee_state %}
Legal fee state in the termination.
{% enddocs %}

{% docs dim_eor_contracts__termination_legal_review_hours_to_confirmed %}
Hours taken for legal review step to be confirmed.
{% enddocs %}

{% docs dim_eor_contracts__termination_legal_review_step__severance_type %}
Severance type from the legal review step.
{% enddocs %}

{% docs dim_eor_contracts__termination_legal_review_step__status %}
Status of the legal review step.
{% enddocs %}

{% docs dim_eor_contracts__termination_offboarding_payments_hours_to_confirmed %}
Hours taken for offboarding payments step to be confirmed.
{% enddocs %}

{% docs dim_eor_contracts__termination_offboarding_payments_step__is_severance_confirmed %}
Flag indicating whether severance is confirmed in the offboarding payments step.
{% enddocs %}

{% docs dim_eor_contracts__termination_offcycle_invoice_hours_to_confirmed %}
Hours taken for off-cycle invoice step to be confirmed.
{% enddocs %}

{% docs dim_eor_contracts__termination_prm_status %}
PRM request statuses in the termination.
{% enddocs %}

{% docs dim_eor_contracts__termination_pto_amount %}
The amount of PTO (Paid Time Off) in the termination.
{% enddocs %}

{% docs dim_eor_contracts__termination_pto_state %}
PTO state in the termination.
{% enddocs %}

{% docs dim_eor_contracts__termination_request_hours_to_confirmed %}
Hours taken for the termination request step to be confirmed.
{% enddocs %}

{% docs dim_eor_contracts__termination_request_step__additional_reason %}
Additional reason provided for the termination request.
{% enddocs %}

{% docs dim_eor_contracts__termination_request_step__reason %}
Reason for the termination request.
{% enddocs %}

{% docs dim_eor_contracts__termination_request_step__reason_detail %}
Detailed reason or open comment for the termination request.
{% enddocs %}

{% docs dim_eor_contracts__termination_request_step__severance_amount %}
Severance amount specified in the termination request step.
{% enddocs %}

{% docs dim_eor_contracts__termination_request_step__severance_type %}
Severance type specified in the termination request step.
{% enddocs %}

{% docs dim_eor_contracts__termination_request_step__time_off_used_in_days_by_year %}
Time off used in days, split by year, in the termination request step.
{% enddocs %}

{% docs dim_eor_contracts__termination_resignation_hours_to_confirmed %}
Hours taken for the resignation step to be confirmed.
{% enddocs %}

{% docs dim_eor_contracts__termination_severance_amount %}
The amount of severance in the termination.
{% enddocs %}

{% docs dim_eor_contracts__termination_severance_state %}
Severance state in the termination.
{% enddocs %}

{% docs dim_eor_contracts__termination_status %}
Current status of the termination.
{% enddocs %}

{% docs dim_eor_contracts__termination_time_off_used_in_days %}
Total time off used in days in the termination.
{% enddocs %}

{% docs dim_eor_contracts__termination_triggered_by %}
Enum indicating whether the termination was triggered by the client or employee.
{% enddocs %}

{% docs dim_eor_contracts__termination_type %}
Type of termination (e.g., voluntary, involuntary).
{% enddocs %}

{% docs dim_eor_contracts__termination_unenrollment_hours_to_confirmed %}
Hours taken for unenrollment step to be confirmed.
{% enddocs %}

{% docs dim_eor_contracts__time_off_type %}
Type of time off (e.g., vacation, sick leave)
{% enddocs %}

{% docs dim_eor_contracts__timezone %}
Contract timezone
{% enddocs %}

{% docs dim_eor_contracts__total_acrrual_deposit_paid_usd %}
Total accrued deposit paid in USD
{% enddocs %}

{% docs dim_eor_contracts__total_active_payslips %}
Total number of active payslips
{% enddocs %}

{% docs dim_eor_contracts__total_active_payslips_approved %}
Total number of approved active payslips
{% enddocs %}

{% docs dim_eor_contracts__total_active_payslips_pending_approval %}
Total number of active payslips pending approval
{% enddocs %}

{% docs dim_eor_contracts__total_deposit_paid_usd %}
Total deposit paid in USD
{% enddocs %}

{% docs dim_eor_contracts__total_missing_files %}
Total number of missing files
{% enddocs %}

{% docs dim_eor_contracts__total_non_optional_missing_files %}
Total number of non-optional missing files
{% enddocs %}

{% docs dim_eor_contracts__total_non_optional_requirements %}
Total number of non-optional requirements
{% enddocs %}

{% docs dim_eor_contracts__total_non_optional_uploaded_files %}
Total number of non-optional uploaded files
{% enddocs %}

{% docs dim_eor_contracts__total_requirements %}
Total number of requirements
{% enddocs %}

{% docs dim_eor_contracts__total_uploaded_files %}
Total number of uploaded files
{% enddocs %}

{% docs dim_eor_contracts__variable %}
Variable costs in contract currency
{% enddocs %}

{% docs dim_eor_contracts__was_healthcare_ever_enrolled %}
Flag indicating if healthcare was ever enrolled
{% enddocs %}

{% docs dim_eor_contracts__was_healthcare_ever_offered %}
Flag indicating if healthcare was ever offered
{% enddocs %}

{% docs dim_eor_contracts__was_migrated_to_gp %}
Flag indicating if the contract was migrated to GP
{% enddocs %}

{% docs dim_eor_contracts__actual_start_date %}
Actual start date of employment
{% enddocs %}

{% docs dim_eor_contracts__additional_information_reviewed_at %}
Date when additional information was reviewed
{% enddocs %}

{% docs dim_eor_contracts__bank_info_updated_at %}
Date when bank information was updated
{% enddocs %}

{% docs dim_eor_contracts__benefit_reporting_end_date %}
End date for benefit reporting
{% enddocs %}

{% docs dim_eor_contracts__client_sign_sow_at %}
Date when the client signed the SOW
{% enddocs %}

{% docs dim_eor_contracts__created_at %}
Contract creation timestamp
{% enddocs %}

{% docs dim_eor_contracts__deel_countersign_ea_at %}
Date when Deel countersigned the EA
{% enddocs %}

{% docs dim_eor_contracts__deel_sign_sow_at %}
Date when Deel signed the SOW
{% enddocs %}

{% docs dim_eor_contracts__ea_client_reviewed_at %}
Date when EA was reviewed by the client
{% enddocs %}

{% docs dim_eor_contracts__employee_selected_health_plan_enrolled_at %}
Date when the employee selected health plan was enrolled
{% enddocs %}

{% docs dim_eor_contracts__employee_selected_health_plan_updated_at %}
Date when the employee selected health plan was updated
{% enddocs %}

{% docs dim_eor_contracts__employee_sign_ea_at %}
Date when the employee signed the EA
{% enddocs %}

{% docs dim_eor_contracts__end_date %}
Final end date set on termination processing
{% enddocs %}

{% docs dim_eor_contracts__end_date_confirmed_at %}
Date when the end date was confirmed
{% enddocs %}

{% docs dim_eor_contracts__ending_approved_at %}
Date when the ending was approved
{% enddocs %}

{% docs dim_eor_contracts__ending_documents_confirmed_at %}
Date when ending documents were confirmed
{% enddocs %}

{% docs dim_eor_contracts__ending_final_payment_confirmed_at %}
Date when the ending final payment was confirmed
{% enddocs %}

{% docs dim_eor_contracts__eor_contract_updated_at %}
Date when the EOR contract was updated
{% enddocs %}

{% docs dim_eor_contracts__eor_expected_pay_date %}
Expected pay date for EOR
{% enddocs %}

{% docs dim_eor_contracts__first_deposit_created_at %}
Date when the first deposit was created
{% enddocs %}

{% docs dim_eor_contracts__first_deposit_due_at %}
Due date for the first deposit
{% enddocs %}

{% docs dim_eor_contracts__first_deposit_paid_at %}
Date when the first deposit was paid
{% enddocs %}

{% docs dim_eor_contracts__first_redline_requested_at %}
Date when the first redline was requested
{% enddocs %}

{% docs dim_eor_contracts__first_rejection_at %}
Date of the first rejection
{% enddocs %}

{% docs dim_eor_contracts__health_insurance_last_ingest_at %}
Date of the last health insurance ingest
{% enddocs %}

{% docs dim_eor_contracts__health_insurance_update_at %}
Date when health insurance was last updated
{% enddocs %}

{% docs dim_eor_contracts__health_plan_enrolled_at %}
Date when the health plan was enrolled
{% enddocs %}

{% docs dim_eor_contracts__health_plan_updated_at %}
Date when the health plan was last updated
{% enddocs %}

{% docs dim_eor_contracts__last_onhold_note_created_at %}
Date when the last on-hold note was created
{% enddocs %}

{% docs dim_eor_contracts__last_profile_note_created_at %}
Date when the last profile note was created
{% enddocs %}

{% docs dim_eor_contracts__late_start_date %}
Date of late employee start date if applicable
{% enddocs %}

{% docs dim_eor_contracts__msa_client_signed_at %}
Date when the MSA was signed by the client
{% enddocs %}

{% docs dim_eor_contracts__msa_deel_signed_at %}
Date when the MSA was signed by Deel
{% enddocs %}

{% docs dim_eor_contracts__msa_effective_date %}
Effective date of the MSA
{% enddocs %}

{% docs dim_eor_contracts__onboarding_created_at %}
Date when onboarding was created
{% enddocs %}

{% docs dim_eor_contracts__onboarding_ea_signing_paused_estimated_resume_date %}
Estimated resume date for EA signing in paused onboarding
{% enddocs %}

{% docs dim_eor_contracts__onboarding_updated_at %}
Date when onboarding was last updated
{% enddocs %}

{% docs dim_eor_contracts__onboarding_work_eligibility_data_onhold_eta_resume_date %}
Estimated resume date for work eligibility data on-hold in onboarding
{% enddocs %}

{% docs dim_eor_contracts__proof_of_work_expiration_date %}
Expiration date for proof of work
{% enddocs %}

{% docs dim_eor_contracts__quote_requested_at %}
Date quote was requested
{% enddocs %}

{% docs dim_eor_contracts__quote_responded_at %}
Date quote was responded to
{% enddocs %}

{% docs dim_eor_contracts__quote_sent_to_client_at %}
Date quote was sent to the client
{% enddocs %}

{% docs dim_eor_contracts__registered_by_icp_at %}
Date when registered by ICP
{% enddocs %}

{% docs dim_eor_contracts__salary_effective_at %}
Effective date of salary
{% enddocs %}

{% docs dim_eor_contracts__sent_to_client_at %}
Date contract sent to the client
{% enddocs %}

{% docs dim_eor_contracts__sent_to_employee_at %}
Date contract sent to the employee
{% enddocs %}

{% docs dim_eor_contracts__sow_client_signed_at %}
Date when the SOW was signed by the client
{% enddocs %}

{% docs dim_eor_contracts__sow_created_at %}
Date when the SOW was created
{% enddocs %}

{% docs dim_eor_contracts__sow_deel_countersign_ea_at %}
Date when the SOW was countersigned by Deel and EA
{% enddocs %}

{% docs dim_eor_contracts__sow_effective_date %}
Effective date of the SOW
{% enddocs %}

{% docs dim_eor_contracts__sow_employee_signed_at %}
Date when the SOW was signed by the employee
{% enddocs %}

{% docs dim_eor_contracts__sow_eor_client_signed_at %}
Date when the SOW was signed by EOR and client
{% enddocs %}

{% docs dim_eor_contracts__sow_eor_employee_signed_at %}
Date when the SOW was signed by EOR and employee
{% enddocs %}

{% docs dim_eor_contracts__sow_updated_at %}
Date when the SOW was last updated
{% enddocs %}

{% docs dim_eor_contracts__start_date %}
Employment start date
{% enddocs %}

{% docs dim_eor_contracts__start_end_date_updated_at %}
Date when the start and end dates were last updated
{% enddocs %}

{% docs dim_eor_contracts__step_signup_at %}
Date when the signup step was completed
{% enddocs %}

{% docs dim_eor_contracts__termination_cancelled_at %}
Date when the termination was cancelled
{% enddocs %}

{% docs dim_eor_contracts__termination_completed_end_date %}
Date when the termination was completed
{% enddocs %}

{% docs dim_eor_contracts__termination_created_at %}
Date when the termination was created
{% enddocs %}

{% docs dim_eor_contracts__termination_csm_review_step__confirmed_at %}
Date when the CSM review step was confirmed in termination
{% enddocs %}

{% docs dim_eor_contracts__termination_deposit_refund_step__confirmed_at %}
Date when the termination deposit refund step was confirmed
{% enddocs %}

{% docs dim_eor_contracts__termination_deposit_refund_step__sent_at %}
Date when the termination deposit refund step was sent
{% enddocs %}

{% docs dim_eor_contracts__termination_desired_end_date %}
Desired end date in termination
{% enddocs %}

{% docs dim_eor_contracts__termination_documents_step__confirmed_at %}
Date when the termination documents step was confirmed
{% enddocs %}

{% docs dim_eor_contracts__termination_end_date %}
Actual end date in termination
{% enddocs %}

{% docs dim_eor_contracts__termination_end_details_step__confirmed_at %}
Date when the termination end details step was confirmed
{% enddocs %}

{% docs dim_eor_contracts__termination_ex_review_step__confirmed_at %}
Date when the termination exception review step was confirmed
{% enddocs %}

{% docs dim_eor_contracts__termination_fee_and_adjustments_step__confirmed_at %}
Date when the termination fee and adjustments step was confirmed
{% enddocs %}

{% docs dim_eor_contracts__termination_last_step_confirmed_at %}
Date when the last termination step was confirmed
{% enddocs %}

{% docs dim_eor_contracts__termination_legal_review_step__confirmed_at %}
Date when the termination legal review step was confirmed
{% enddocs %}

{% docs dim_eor_contracts__termination_off_cycle_step__confirmed_at %}
Date when the termination off-cycle step was confirmed
{% enddocs %}

{% docs dim_eor_contracts__termination_offboarding_payments_step__confirmed_at %}
Date when the termination offboarding payments step was confirmed
{% enddocs %}

{% docs dim_eor_contracts__termination_request_step__confirmed_at %}
Date when the termination request step was confirmed
{% enddocs %}

{% docs dim_eor_contracts__termination_resignation_step__confirmed_at %}
Date when the termination resignation step was confirmed
{% enddocs %}

{% docs dim_eor_contracts__termination_unenrollment_step__confirmed_at %}
Date when the termination unenrollment step was confirmed
{% enddocs %}

{% docs dim_eor_contracts__termination_updated_at %}
Date when the termination was last updated
{% enddocs %}

{% docs dim_eor_contracts__updated_at %}
Contract update date
{% enddocs %}

{% docs dim_eor_contracts__is_healthcare_benefit_offered %}
Flag (T/F) indicating if healthcare benefit was ever offered to an employee
{% enddocs %}

{% docs dim_eor_contracts__is_life_benefit_offered %}
Flag (T/F) indicating if life insurance benefit was ever offered to an employee
{% enddocs %}

{% docs dim_eor_contracts__is_pension_benefit_offered %}
Flag (T/F) indicating if pension benefit was ever offered to an employee
{% enddocs %}

{% docs dim_eor_contracts__is_meal_voucher_benefit_offered %}
Flag (T/F) indicating if meal voucher benefit was ever offered to an employee
{% enddocs %}

{% docs dim_eor_contracts__is_enrolled_to_healthcare_benefit %}
Flag (T/F) indicating if employee is currently enrolled to a healthcare benefit
{% enddocs %}

{% docs dim_eor_contracts__is_enrolled_to_life_benefit %}
Flag (T/F) indicating if employee is currently enrolled to a life insurance benefit
{% enddocs %}

{% docs dim_eor_contracts__is_enrolled_to_pension_benefit %}
Flag (T/F) indicating if employee is currently enrolled to a pension benefit
{% enddocs %}

{% docs dim_eor_contracts__is_enrolled_to_meal_voucher_benefit %}
Flag (T/F) indicating if employee is currently enrolled to a meal voucher benefit
{% enddocs %}

{% docs dim_eor_contracts__was_job_title_or_scope_edited_by_deel_employee %}
Boolean indicating if job title/description was edited by an internal Deel employee to validate quote.
{% enddocs %}

{% docs dim_eor_contracts__is_job_scope_and_title_from_template %}
Flag indicating if job scope was filled via a pre-existing template
{% enddocs %}

{% docs dim_eor_contracts__total_monthly_allowance %}
Total recurring monthly allowance received in contract currency.
{% enddocs %}

{% docs dim_eor_contracts__total_non_recurring_allowance %}
Total non-recurring (one-off) allowance ever received in contract currency.
{% enddocs %}

{% docs dim_eor_contracts__is_probable_fake_quote %}
Flag indicating if EOR contract is most likely a fake quote. Not expected to be 100% accurate.
{% enddocs %}

{% docs dim_eor_contracts__org_first_eor_contract_onboarded_at %}
Timestamp when the contract's organization had its first EOR contract onboarding completed
{% enddocs %}

{% docs dim_eor_contracts__is_org_first_eor_contract_onboarded %}
Flag indicating if the contract is its organization's first EOR contract that completed onboarding
{% enddocs %}

{% docs dim_eor_contracts__org_first_eor_contract_created_at %}
Timestamp when the contract's organization created its first EOR contract.
{% enddocs %}

{% docs dim_eor_contracts__is_org_first_eor_contract_created %}
Flag indicating if the contract is its organization's first EOR contract created.
{% enddocs %}

## Organization EOR Deposit Rules

{% docs organization_eor_deposit_rules__eor_deposit_unique_id %}
Unique key calculated as a concatenation of Organization ID and Country.
{% enddocs %}

{% docs organization_eor_deposit_rules__num_contracts %}
Number of EOR contracts for which the deposit exception applies
{% enddocs %}

{% docs organization_eor_deposit_rules__exception_type %}
Type of exception. It could be 'Organization level' or 'Country level' exception
{% enddocs %}

## EOR Amendment Flows

{% docs eor_amendment_flows__custom_amendment_type %}
For amendments with type = 'CUSTOM', indicates which field is changed (or 'Other' if not one of the defaults)
{% enddocs %}

{% docs eor_amendment_flows__custom_amendment_context %}
For amendments with type = 'CUSTOM', indicates the technical name of field changed or provides additional context
{% enddocs %}

{% docs eor_amendment_flows__custom_amendment_description %}
For amendments with type = 'CUSTOM', description of the amendment
{% enddocs %}

{% docs eor_amendment_flows__amendment_activated_timestamp %}
Time when amendment flow was activated
{% enddocs %}

{% docs eor_amendment_flows__amendment_submitted_by_client_timestamp %}
Time when amendment was submitted by the client
{% enddocs %}

{% docs eor_amendment_flows__amendment_sow_sent_to_client_first_timestamp %}
Time when the first version of the amendment SOW was sent to the client
{% enddocs %}

{% docs eor_amendment_flows__amendment_sow_sent_to_client_last_timestamp %}
Time when the last version of the amendment SOW was sent to the client
{% enddocs %}

{% docs eor_amendment_flows__amendment_sow_signed_by_client_timestamp %}
Time when the amendment SOW was signed by the client
{% enddocs %}

{% docs eor_amendment_flows__amendment_ea_sent_to_employee_first_timestamp %}
Time when the first version of the amendment EA was sent to the employee
{% enddocs %}

{% docs eor_amendment_flows__amendment_ea_sent_to_employee_last_timestamp %}
Time when the last version of the amendment EA was sent to the employee
{% enddocs %}

{% docs eor_amendment_flows__amendment_ea_sent_signed_by_employee_timestamp %}
Time when the signed amendment EA was sent by the employee
{% enddocs %}

{% docs eor_amendment_flows__amendment_rejected_by_deel_timestamp %}
Time when the amendment was rejected by Deel
{% enddocs %}

{% docs eor_amendment_flows__amendment_cancelled_by_client_timestamp %}
Time when the amendment was cancelled by the client
{% enddocs %}

{% docs eor_amendment_flows__amendment_ea_countersigned_by_deel_timestamp %}
Time when the EA was countersigned by Deel
{% enddocs %}

{% docs eor_amendment_flows__current_statuses_admin_platform_names %}
Names of all current statuses as seen on the Admin Platform
{% enddocs %}

## EOR Amendment Flow Items

{% docs eor_amendment_flow_items__unique_key %}
Unique key consisting of amendment_item_id and custom_amendment_item_id
{% enddocs %}

{% docs eor_amendment_flow_items__amendment_flow_id %}
Amendment Flow ID
{% enddocs %}

{% docs eor_amendment_flow_items__amendment_item_id %}
Raw Amendment Item ID
{% enddocs %}

{% docs eor_amendment_flow_items__custom_amendment_item_id %}
ID specifically for Custom Amendment Items
{% enddocs %}

{% docs eor_amendment_flow_items__custom_amendment_legal_ticket_id %}
Internal Ticket identifier for Custom Amendments
{% enddocs %}

{% docs eor_amendment_flow_items__context %}
Technical names of amendment items. If item = 'Other (Custom)', specifies the amendment request further.
{% enddocs %}

{% docs eor_amendment_flow_items__custom_amendment_description %}
Description providing further context to Custom amendments.
{% enddocs %}

{% docs eor_amendment_flow_items__custom_amendment_rejection_reason %}
Rejection reason for Custom amendments
{% enddocs %}

{% docs eor_amendment_flow_items__custom_amendment_status %}
Status for Custom amendments
{% enddocs %}

{% docs eor_amendment_flow_items__item %}
Human-readable item amended
{% enddocs %}

{% docs eor_amendment_flow_items__new_value %}
New value after amendment
{% enddocs %}

{% docs eor_amendment_flow_items__previous_value %}
Previous value before amendment
{% enddocs %}

{% docs eor_amendment_flow_items__amendment_settings_id %}
ID corresponding to settings of the amendment item
{% enddocs %}

{% docs eor_amendment_flow_items__setting_type %}
Type corresponding to settings of the amendment item
{% enddocs %}

{% docs eor_amendment_flow_items__setting_country %}
Country corresponding to settings of the amendment item. Each item in each country as a unique setting.
{% enddocs %}

{% docs eor_amendment_flow_items__is_countersign_enabled %}
Item Setting indicating whether countersign is enabled.
{% enddocs %}

{% docs eor_amendment_flow_items__is_probation_removal_allowed %}
Item Setting indicating whether removal of probation period is allowed.
{% enddocs %}

{% docs eor_amendment_flow_items__is_backdating_allowed %}
Item Setting indicating whether backdating is allowed.
{% enddocs %}

# EOR Redline Requests

{% docs eor_redline_requests__redline_request_status_on_admin_platform %}
Name of current statuse as seen on the Admin Platform
{% enddocs %}

# Benefit Enrollment History

{% docs fact_ba_benefit_enrollment_history__ba_benefit_provider_id %}
Benefit Provider ID
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__ba_contract_benefit_id %}
ID of the specific benefit
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__contract_id %}
Contract ID
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__contract_oid %}
Contract OID
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__benefit_provider_name %}
Benefit Provider Name
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__benefit_type %}
Type of benefit
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__contract_type %}
Type of contract
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__country %}
Country of contract
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__currency %}
Currency of contract
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__employee_period_contribution %}
Total contribution by employee + client for the period. 
Note: The column name is a misnomer, as this includes both employee and client contributions. 
Column name is kept as "employee" to remain consistent with existing Benefits data on Prod.
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__month %}
Month of the data snapshot
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__premium_percent %}
Percentage of premium that Deel keeps as revenue
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__revenue_share_amount %}
Deel's revenue share, calculated as total_period_contribution * premium_percent
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__revenue_share_amount_usd %}
Deel's revenue share converted to USD, calculated as calculated as total_period_contribution_usd * premium_percent
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__status %}
Benefit enrollment status. Logic is slightly modified from other benefits data in order to account for snapshot behavior
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__total_period_contribution %}
Total contribution by employee + client for the period. This is the actual amount expected to be paid by the 
employee + client in the currency of the contract
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__total_period_contribution_usd %}
total_period_contribution converted to USD
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__unique_key %}
Unique key for the specific Benefit on the specific Month
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__is_offered %}
Indicates if the benefit was offered by the client to the employee
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__is_active %}
Indicates if the contract was active on the specified month
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__contract_end_at %}
End date of the contract
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__estimated_enrolled_at %}
Estimated enrollment date of the benefit. 
Obtained by getting the datetime of the first snapshot in which the benefit was enrolled.
{% enddocs %}

=======
# EOR Overlapping Contracts 

{% docs eor_overlapping_contracts__employee_profile_id %}
Employee Profile ID with overlapping contracts
{% enddocs %}

{% docs eor_overlapping_contracts__first_contract_id %}
Contract ID of the first occurring contract
{% enddocs %}

{% docs eor_overlapping_contracts__first_contract_oid %}
Contract OID of the first occurring contract
{% enddocs %}

{% docs eor_overlapping_contracts__second_contract_id %}
Contract ID of the second occurring contract
{% enddocs %}

{% docs eor_overlapping_contracts__second_contract_oid %}
Contract OID of the first occurring contract
{% enddocs %}

{% docs eor_overlapping_contracts__days_to_resolution %}
Number of days until resolution date. Resolution date is the earliest among when termination was requested, or when one contract became inactive.
If this is negative, it means a termination was already requested before the overlap began.
{% enddocs %}

{% docs eor_overlapping_contracts__days_to_resolution_via_termination %}
Number of days until resolution date specifically via termination. Resolution date is when the termination was requested.
If this is negative, it means a termination was already requested before the overlap began.
{% enddocs %}

{% docs eor_overlapping_contracts__first_contract_resolution_status %}
Exact status of the first contract when it became inactive.
{% enddocs %}

{% docs eor_overlapping_contracts__is_resolved %}
TRUE if the overlap has been resolved.
{% enddocs %}

{% docs eor_overlapping_contracts__is_termination_in_progress_or_completed %}
TRUE if at least one of the contracts has an ongoing or completed termination.
{% enddocs %}

{% docs eor_overlapping_contracts__is_true_overlap %}
TRUE if the actual start and end dates of the contracts overlap. 
If FALSE, then the start and end dates don't overlap, but contracts were in-progress at the same time. 
This may happen when the second contract has been fully signed, and we are simply waiting for its start date to lapse.
{% enddocs %}

{% docs eor_overlapping_contracts__second_contract_resolution_status %}
Exact status of the second contract when it became inactive.
{% enddocs %}

{% docs eor_overlapping_contracts__first_contract_end_at %}
End date of first contract
{% enddocs %}

{% docs eor_overlapping_contracts__first_contract_in_progress_at %}
First occurence of when the first contract became active 
{% enddocs %}

{% docs eor_overlapping_contracts__first_contract_out_of_progress_at %}
Last occurrence of when the first contract became inactive
{% enddocs %}

{% docs eor_overlapping_contracts__first_contract_start_at %}
Start date of the first contract
{% enddocs %}

{% docs eor_overlapping_contracts__first_contract_termination_requested_at %}
Timestamp when termination was requested for the first contract
{% enddocs %}

{% docs eor_overlapping_contracts__resolved_at %}
Earliest time among when termination was requested, or when one contract became inactive.
{% enddocs %}

{% docs eor_overlapping_contracts__second_contract_end_at %}
End date of second contract
{% enddocs %}

{% docs eor_overlapping_contracts__second_contract_in_progress_at %}
First occurence of when the second contract became active 
{% enddocs %}

{% docs eor_overlapping_contracts__second_contract_out_of_progress_at %}
Last occurrence of when the second contract became inactive
{% enddocs %}

{% docs eor_overlapping_contracts__second_contract_start_at %}
Start date of the second contract
{% enddocs %}

{% docs eor_overlapping_contracts__second_contract_termination_requested_at %}
Timestamp when termination was requested for the second contract
{% enddocs %}

{% docs eor_overlapping_contracts__soonest_contract_end_at %}
Earliest end date between the contracts
{% enddocs %}

{% docs eor_overlapping_contracts__soonest_termination_requested_at %}
Earliest termination request date between the contracts
{% enddocs %}

{% docs eor_overlapping_contracts__first_contract_country %}
Contract country of the first overlapping contract
{% enddocs %}

{% docs eor_overlapping_contracts__second_contract_country %}
Contract country of the second overlapping contract
{% enddocs %}

{% docs eor_overlapping_contracts__first_contract_hrx_owners %}
HRX Country owners of the first contract country
{% enddocs %}

{% docs eor_overlapping_contracts__second_contract_hrx_owners %}
HRX Country owners of the second contract country
{% enddocs %}

{% docs eor_overlapping_contracts__all_hrx_owners %}
All HRX Country owners of both contracts consolidated
{% enddocs %}


# EOR Incorrect Quote Validation Reports

{% docs eor_incorrect_quote_validation_reports__contract_id_first_created_after_report %}
Contract ID of the first contract created by client after submitting the incorrect quote validation report.
{% enddocs %}

{% docs eor_incorrect_quote_validation_reports__contract_oid_first_created_after_report %}
Contract OID of the first contract created by client after submitting the incorrect quote validation report.
{% enddocs %}

{% docs eor_incorrect_quote_validation_reports__eor_contract_id_first_created_after_report %}
EOR Contract ID of the first contract created by client after submitting the incorrect quote validation report.
{% enddocs %}

{% docs eor_incorrect_quote_validation_reports__time_from_report_to_first_contract_creation_minutes %}
Minutes between submitting the incorrect quote validation report and creation of the first contract created by client after the report.
{% enddocs %}

{% docs eor_incorrect_quote_validation_reports__was_contract_creation_completed %}
Boolean indicating if the contract being created upon submission of the incorrect quote validation report was finished being created.
This assumes that if the first contract created after the report was created less than an hour after, then it must be the same contract
that was being created.
{% enddocs %}

{% docs eor_incorrect_quote_validation_reports__contract_first_created_after_report_at %}
Contract creation timestamp of the first contract created by client after submitting the incorrect quote validation report.
{% enddocs %}

# EOR Quote Validation Logs


{% docs eor_quote_validation_logs__is_ai_validation_task_1_passed %}
Indicates if AI Validation Task with ID 1 passed during the EOR Quote Creation process. 
This tests if any possible name of company, investors, or partners is mentioned in the Job Scope.
{% enddocs %}

{% docs eor_quote_validation_logs__is_ai_validation_task_2_passed %}
Indicates if AI Validation Task with ID 2 passed during the EOR Quote Creation process. 
This tests if the Job Scope is a correct and relevant job description for the Job Title.
{% enddocs %}

{% docs eor_quote_validation_logs__is_ai_validation_task_38_passed %}
Indicates if AI Validation Task with ID 38 passed during the EOR Quote Creation process.
This tests if the Job Scope contains the company acronym.
{% enddocs %}

{% docs eor_quote_validation_logs__is_ai_validation_task_3_passed %}
Indicates if AI Validation Task with ID 3 passed during the EOR Quote Creation process.
This tests if the Job Scope contains the following: 
- Seperate lists of requirements and responsibilities
- Motivation points
- Employee's education/qualifications/abilities
- How to treat others or the style in which to communicate with them
- Numerical KPIs
- Words: you, they, we
- Company general information such as company description or goals of the company
{% enddocs %}

{% docs eor_quote_validation_logs__is_ai_validation_task_4_passed %}
Indicates if AI Validation Task with ID 4 passed during the EOR Quote Creation process.
This tests if the Job Scope is too general/generic.
{% enddocs %}

{% docs eor_quote_validation_logs__is_ai_validation_task_5_passed %}
Indicates if AI Validation Task with ID 5 passed during the EOR Quote Creation process.
This tests if the Job Scope contains any specific information on the following: 
Salary, work schedule, specific travel dates, information on budgeting, or information on holidays
{% enddocs %}

{% docs eor_quote_validation_logs__is_static_validation_task_scope_contains_names_passed %}
Indicates if Static Validation Task checking if the job scope contains names passed during the EOR Quote Creation process
{% enddocs %}

{% docs eor_quote_validation_logs__is_static_validation_task_scope_too_short_passed %}
Indicates if Static Validation Task checking if the job scope is too short passed during the EOR Quote Creation process
{% enddocs %}

{% docs eor_quote_validation_logs__is_static_validation_task_title_contains_employee_name_passed %}
Indicates if Static Validation Task checking if the job title contains the employee's name passed during the EOR Quote Creation process
{% enddocs %}

# EOR Onboarding Obstacle Flags

{% docs eor_onboarding_obstacle_flags__eor_contract_id %}
EOR Contract ID
{% enddocs %}

{% docs eor_onboarding_obstacle_flags__onboarding_flow_id %}
Onboarding Flow ID. Has a 1:1 relationship with the EOR Contract ID.
{% enddocs %}

{% docs eor_onboarding_obstacle_flags__has_amendment_pre_ea %}
Indicates if the contract had any SOW amendments before the EA was sent/signed.
{% enddocs %}

{% docs eor_onboarding_obstacle_flags__has_ea_client_review %}
Indicates if Onboarding has reached the EA Client review step
{% enddocs %}

{% docs eor_onboarding_obstacle_flags__has_mobility_visa %}
Indicates if the contract has a mobility visa
{% enddocs %}

{% docs eor_onboarding_obstacle_flags__has_no_obstacles %}
Indicates if the contract did not encounter any obstacles included on this table
{% enddocs %}

{% docs eor_onboarding_obstacle_flags__has_qes %}
Indicates if the contract SOW has a Qualified Electronic Signature
{% enddocs %}

{% docs eor_onboarding_obstacle_flags__onboarding_duration_percentile_group %}
The percentile group the contract belongs in based on Onboarding duration
{% enddocs %}

{% docs eor_onboarding_obstacle_flags__qes_count %}
The count of Qualified Electronic Signatures in the initial SOW of the contract
{% enddocs %}

{% docs eor_onboarding_obstacle_flags__first_redline_requested_at %}
""
{% enddocs %}

# dim_ba_benefit_providers_per_country

{% docs dim_ba_benefit_providers_per_country__legal_entity_id %}
ID of Deel Legal Entity corresponding to the country 
{% enddocs %}

{% docs dim_ba_benefit_providers_per_country__country_code %}
2-Letter Country Code
{% enddocs %}

{% docs dim_ba_benefit_providers_per_country__country_name %}
Country Name
{% enddocs %}

{% docs dim_ba_benefit_providers_per_country__global_providers_health %}
List of Global providers providing health insurance in the country
{% enddocs %}

{% docs dim_ba_benefit_providers_per_country__global_providers_life %}
List of Global providers providing life insurance in the country
{% enddocs %}

{% docs dim_ba_benefit_providers_per_country__global_providers_meal_vouchers %}
List of Global providers providing meal voucher benefits in the country
{% enddocs %}

{% docs dim_ba_benefit_providers_per_country__global_providers_pension %}
List of Global providers providing pension benefits in the country
{% enddocs %}

{% docs dim_ba_benefit_providers_per_country__legal_entity_name %}
Name of Deel Legal Entity corresponding to the country 
{% enddocs %}

{% docs dim_ba_benefit_providers_per_country__local_providers_health %}
List of local providers providing health insurance in the country
{% enddocs %}

{% docs dim_ba_benefit_providers_per_country__local_providers_life %}
List of local providers providing life insurance in the country
{% enddocs %}

{% docs dim_ba_benefit_providers_per_country__local_providers_meal_vouchers %}
List of local providers providing meal voucher benefits in the country
{% enddocs %}

{% docs dim_ba_benefit_providers_per_country__local_providers_pension %}
List of local providers providing pension benefits in the country
{% enddocs %}

# dim_employee_contract_additional_info
{% docs dim_employee_contract_additional_info__years_in_same_position %}
Provided manually by the employee: number of years worked in a similar job (ie. years of experience)
{% enddocs %}

# eor_contract_templates

{% docs eor_contract_templates__is_bilingual %}
Flag indicating if the contract template includes a secondary language
{% enddocs %}

{% docs eor_contract_templates__legal_owner_name %}
Name seen in profile of Legal Owner of the template
{% enddocs %}

{% docs eor_contract_templates__organization_name %}
Name of organization using the template
{% enddocs %}

{% docs eor_contract_templates__region_name %}
Name of region where the template applies
{% enddocs %}

{% docs eor_contract_templates__template_name %}
Full name of the template
{% enddocs %}

{% docs eor_contract_templates__language %}
Secondary language of template
{% enddocs %}

# i9_sections_1
{% docs i9_sections_1__reviewer_name %}
Name of the user who reviewed the document. This is linked by the user_id of the reviewer.
{% enddocs %}

{% docs i9_sections_1__reviewer_username %}
Username of the user who reviewed the document. This is linked by the user_id of the reviewer.
{% enddocs %}