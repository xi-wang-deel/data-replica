# int_eor_contracts 

{% docs int_eor_contracts__unique_key %}
Unique key
{% enddocs %}

{% docs int_eor_contracts__active_eor_sow_id %}
ID of the contract's active SOW (foreign key to fact_eor_sow table).
{% enddocs %}

{% docs int_eor_contracts__contract_oid %}
Hashed ID for the EOR contract, used on Deel Platform.
{% enddocs %}

{% docs int_eor_contracts__employee_contract_oid %}
Hashed ID for the employee's contract, used on Deel Platform.
{% enddocs %}

{% docs int_eor_contracts__organization_id %}
ID representing the organization associated with the contract.
{% enddocs %}

{% docs int_eor_contracts__contract_admin_dash_link %}
Link to the contract on the admin dashboard.
{% enddocs %}

{% docs int_eor_contracts__employee_contract_admin_dash_link %}
Link to the employee's contract on the admin dashboard.
{% enddocs %}

{% docs int_eor_contracts__organization_name %}
Name of the organization associated with the contract.
{% enddocs %}

{% docs int_eor_contracts__employment_country_name %}
Name of the country of employment
{% enddocs %}

{% docs int_eor_contracts__deel_region %}
Deel region where the contract is active.
{% enddocs %}

{% docs int_eor_contracts__employment_state_name %}
Full name of state of employment. Only applicable to Canada.
{% enddocs %}

{% docs int_eor_contracts__first_rejection_type %}
Type of the first EOR quote rejection (Rejected by client vs. Rejected by Deel)
{% enddocs %}

{% docs int_eor_contracts__first_rejection_reason %}
Reason for the first EOR quote rejection.
{% enddocs %}

{% docs int_eor_contracts__first_rejection_message %}
Detailed reason the first EOR quote rejection.
{% enddocs %}

{% docs int_eor_contracts__compensation_rate_effective_timezone %}
Compensation rate effective date in the timezone of the contract. 
{% enddocs %}

{% docs int_eor_contracts__step_additional_details %}
Status of additional_details step in onboarding
{% enddocs %}

{% docs int_eor_contracts__step_bank_details %}
Status of bank_details step during onboarding
{% enddocs %}

{% docs int_eor_contracts__step_compliance_docs %}
Status of compliance_docs step during onboarding
{% enddocs %}

{% docs int_eor_contracts__step_deposit %}
Status of deposit step during onboarding
{% enddocs %}

{% docs int_eor_contracts__step_sexual_harassment_training %}
Status of sexual_harassment_training step during onboarding
{% enddocs %}

{% docs int_eor_contracts__step_sign_contract %}
Status of sign_contract step during onboarding
{% enddocs %}

{% docs int_eor_contracts__step_sign_up %}
Status of sign_up step during onboarding
{% enddocs %}

{% docs int_eor_contracts__step_signing_bonus %}
Status of signing_bonus step during onboarding
{% enddocs %}

{% docs int_eor_contracts__proof_of_work_status %}
Current status of Proof of Work - if null then not reviewed or not required.
{% enddocs %}

{% docs int_eor_contracts__signing_bonus_usd %}
Signing bonus amount in USD
{% enddocs %}

{% docs int_eor_contracts__compensation_rate_number_2dp %}
Annual salary in contract currency, cast as a string with 2 decimal places
{% enddocs %}

{% docs int_eor_contracts__management_fee_usd %}
Monthly management fee in USD
{% enddocs %}

{% docs int_eor_contracts__total_deposit_paid %}
Total amount of deposits paid in local currency.
{% enddocs %}

{% docs int_eor_contracts__total_deposit_paid_usd %}
Total deposit paid in USD
{% enddocs %}

{% docs int_eor_contracts__severance_accrual_amount_paid %}
Total deposit amount amount paid. Formula is total_amount / total_months * paid_months
{% enddocs %}

{% docs int_eor_contracts__severance_accrual_paid_months %}
Number of months of deposit paid
{% enddocs %}

{% docs int_eor_contracts__total_requirements %}
Number of all compliance documents required.
{% enddocs %}

{% docs int_eor_contracts__total_non_optional_requirements %}
Number of non-optional (mandatory) compliance documents required.
{% enddocs %}

{% docs int_eor_contracts__total_uploaded_files %}
Number of all compliance documents provided.
{% enddocs %}

{% docs int_eor_contracts__total_non_optional_uploaded_files %}
Number of non-optional (mandatory) compliance documents provided.
{% enddocs %}

{% docs int_eor_contracts__total_missing_files %}
Number of compliance documents missing.
{% enddocs %}

{% docs int_eor_contracts__total_non_optional_missing_files %}
Number of non-optional (mandatory) compliance documents missing.
{% enddocs %}

{% docs int_eor_contracts__total_acrrual_deposit_paid %}
Total amount of accrual deposits paid in local currency.
{% enddocs %}

{% docs int_eor_contracts__redline_request_count %}
Count of redline requests
{% enddocs %}

{% docs int_eor_contracts__i9_days_left_before_deadline %}
Days left before the deadline for the I9 form
{% enddocs %}

{% docs int_eor_contracts__time_to_quote_responded_minutes %}
Minutes between time the quote was requested (i.e. Contract was created) to the time Deel responded to the quote (i.e. Deel signed the contract with Client)
{% enddocs %}

{% docs int_eor_contracts__time_to_onboard_employee_hours %}
Number of hours it took to onboard the employee, i.e. time between Client signing EOR contract and Deel signing Employee contract
{% enddocs %}

{% docs int_eor_contracts__time_to_onboard_employee_days %}
Number of days it took to onboard the employee, i.e. time between Client signing EOR contract and Deel signing Employee contract
{% enddocs %}

{% docs int_eor_contracts__time_client_signs_msa_to_deposit_paid_minutes %}
Minutes between time client signed EOR contract and time the first deposit was paid
{% enddocs %}

{% docs int_eor_contracts__time_employee_signs_ea_to_client_signs_ea_minutes %}
Minutes between time employee signs EA and time Deel signs EA
{% enddocs %}

{% docs int_eor_contracts__time_quote_requested_to_ea_sign_by_both_parties_hours %}
Hours between time the quote was requested (i.e. Contract was created) to the time Deel signed the Employment Agreement (EA)
{% enddocs %}

{% docs int_eor_contracts__time_quote_requested_to_ea_sign_by_both_parties_days %}
Days between time the quote was requested (i.e. Contract was created) to the time Deel signed the Employment Agreement (EA)
{% enddocs %}

{% docs int_eor_contracts__time_from_quote_request_to_quote_send_to_client_hours %}
Hours between time the quote was requested (i.e. Contract was created) to the time the quote was sent to the client (i.e. The worker/contractor signed the contract)
{% enddocs %}

{% docs int_eor_contracts__time_quote_requested_to_deposit_created_hours %}
Hours between time the quote was requested (i.e. Contract was created) to the time the first deposit was created
{% enddocs %}

{% docs int_eor_contracts__time_deposit_paid_to_ea_sign_by_both_parties_hours %}
Hours between time the first deposit was paid to the time the EA was signed by Deel
{% enddocs %}

{% docs int_eor_contracts__is_definite_contract %}
Flag indicating if the contract has a definite duration
{% enddocs %}

{% docs int_eor_contracts__is_fully_countersigned %}
Flag indicating if the contract is fully countersigned by Client, Employee, and EOR (Deel)
{% enddocs %}

{% docs int_eor_contracts__has_signing_bonus %}
Flag indicating whether contract has a signing bonus.
{% enddocs %}

{% docs int_eor_contracts__has_variable_compensation %}
Flag indicating whether the contract has variable compensation.
{% enddocs %}

{% docs int_eor_contracts__has_probation_period %}
Flag indicating whether there is a probation period.
{% enddocs %}

{% docs int_eor_contracts__is_final_invoice_paid %}
Flag indicating whether the final invoice has been paid. NOTE: Consider deprecating as the field has not been used
{% enddocs %}

{% docs int_eor_contracts__is_active_payroll %}
Is this contract currently on payroll? T/F
{% enddocs %}

{% docs int_eor_contracts__is_ex_onhold %}
Was EX profile note left? T/F
{% enddocs %}

{% docs int_eor_contracts__has_redline_request %}
Flag indicating whether a redline has been requested for the contract
{% enddocs %}

{% docs int_eor_contracts__is_hourly %}
TRUE if the contract is an hourly contract
{% enddocs %}

{% docs int_eor_contracts__is_insurer_full_file %}
True if the contract is fully countersigned, and its status is one of the following: in_progress, processing_payment, completed, cancelled, user_cancelled
{% enddocs %}

{% docs int_eor_contracts__has_up_to_date_bank_info %}
Flag indicating if contract has up-to-date and approved bank information.
{% enddocs %}

{% docs int_eor_contracts__is_onboarding_solved %}
Flag indicating if the employee signed the EA
{% enddocs %}

{% docs int_eor_contracts__contract_updated_at %}
Timestamp when EOR contract (between Client and Deel) was last updated
{% enddocs %}

{% docs int_eor_contracts__employee_profile_updated_at %}
Timestamp when employee profile was last updated
{% enddocs %}

{% docs int_eor_contracts__actual_start_date %}
Actual start date of employment. Differs from start_date if original start date was pushed back.
{% enddocs %}

{% docs int_eor_contracts__actual_start_date_dd_mm_yyyy %}
Actual start date in dd-mm-yyyy format
{% enddocs %}

{% docs int_eor_contracts__end_of_probation_period %}
Date indicating the end of the probation period. Probation period is specified in the SOW.
{% enddocs %}

{% docs int_eor_contracts__contract_end_date %}
Contract end date
{% enddocs %}

{% docs int_eor_contracts__benefit_reporting_end_date %}
End date for benefit reporting. Exact same value as contract_end_date but with different naming for clearer use-case
{% enddocs %}

{% docs int_eor_contracts__termination_completed_end_date %}
Date when termination flow was completed
{% enddocs %}

{% docs int_eor_contracts__benefit_effective_date %}
The date when benefits take effect if any. Typically corresponds to the worker's start date.
{% enddocs %}

{% docs int_eor_contracts__i9_deadline %}
Deadline for the I9 form
{% enddocs %}

{% docs int_eor_contracts__end_date %}
Actual end date of the contract if contract has already ended/been terminated, or anticipated end date if contract is still active.
{% enddocs %}

{% docs int_eor_contracts__salary_end_date %}
Actual end date of the contract if contract has already ended/been terminated, or anticipated end date if contract is still active.
{% enddocs %}

{% docs int_eor_contracts__first_rejection_at %}
Time of the first EOR quote rejection
{% enddocs %}

{% docs int_eor_contracts__quote_sent_to_client_at %}
Time the quote was sent to the client (i.e. The worker/contractor signed the contract)
{% enddocs %}

{% docs int_eor_contracts__deel_sign_sow_at %}
Date when Deel signed the SOW
{% enddocs %}

{% docs int_eor_contracts__client_sign_sow_at %}
Date when the client signed the SOW
{% enddocs %}

{% docs int_eor_contracts__employee_sign_ea_at %}
Date when the employee signed the EA
{% enddocs %}

{% docs int_eor_contracts__deel_countersign_ea_at %}
Date when Deel countersigned the EA
{% enddocs %}

{% docs int_eor_contracts__compensation_effective_date %}
Effective date of compensation rate (salary)
{% enddocs %}

{% docs int_eor_contracts__step_signup_at %}
Timestamp when signup step during onboarding started
{% enddocs %}

{% docs int_eor_contracts__first_deposit_created_at %}
When the EOR contract's first deposit was created (not paid)
{% enddocs %}

{% docs int_eor_contracts__first_deposit_due_at %}
When the EOR contract's first deposit is due
{% enddocs %}

{% docs int_eor_contracts__first_deposit_paid_at %}
Timestamp when first EOR deposit was paid at in the system.
{% enddocs %}

{% docs int_eor_contracts__bank_info_updated_at %}
Timestamp when employee's bank info was updated for the last time.
{% enddocs %}

{% docs int_eor_contracts__last_onhold_note_created_at %}
When was the last EX profile on-hold note left?
{% enddocs %}

{% docs int_eor_contracts__last_profile_note_created_at %}
When was the last profile note created at?
{% enddocs %}

{% docs int_eor_contracts__first_redline_requested_at %}
Time when the first contract redline was requested
{% enddocs %}

{% docs int_eor_contracts__amended_start_timezone %}
Start date of the contract in contract's timezone, but only applies if the start date has been amended within an SOW amendment. Otherwise, this field is null.
{% enddocs %}

{% docs int_eor_contracts__bank_info_payload %}
JSON with all bank details info - you can find it in table format in dim_employee_bank_info.
{% enddocs %}

{% docs int_eor_contracts__current_tags %}
List of current tags associated with the contract.
{% enddocs %}

{% docs int_eor_contracts__is_healthcare_benefit_offered %}
Flag (T/F) indicating if healthcare benefit was ever offered to an employee
{% enddocs %}

{% docs int_eor_contracts__is_life_benefit_offered %}
Flag (T/F) indicating if life insurance benefit was ever offered to an employee
{% enddocs %}

{% docs int_eor_contracts__is_pension_benefit_offered %}
Flag (T/F) indicating if pension benefit was ever offered to an employee
{% enddocs %}

{% docs int_eor_contracts__is_meal_voucher_offered %}
Flag (T/F) indicating if meal voucher benefit was ever offered to an employee
{% enddocs %}

{% docs int_eor_contracts__holidays_per_ea %}
Number of holidays in a year allowable for the contract. 
{% enddocs %}

{% docs int_eor_contracts__has_onboarding_details %}
Flag indicating whether the contract has Onboarding data
{% enddocs %}

{% docs int_eor_contracts__has_termination_details %}
Flag indicating if the contract has a termination flow associated with it. Does not include cancelled termination flows.
{% enddocs %}

{% docs int_eor_contracts__is_termination_in_progress %}
Flag indicating if termination is in progress
{% enddocs %}

{% docs int_eor_contracts__is_termination_completed %}
Flag indicating if termination is completed
{% enddocs %}

{% docs int_eor_contracts__requested_termination_timezone %}
Desired end date specified in Termination, in the timezone of the contract.
{% enddocs %}

{% docs int_eor_contracts__start_end_date_updated_at %}
Date when the start date or end date was last updated
{% enddocs %}

{% docs int_eor_contracts__all_tags %}
All tags existing at either contract-level, profile-level, or organization-level
{% enddocs %}

{% docs int_eor_contracts__allowance_descriptions %}
Comma-separated descriptions of all fixed allowances of the contract
{% enddocs %}

{% docs int_eor_contracts__ammendments_count %}
Number of quote amendments associated with the contract.
{% enddocs %}

{% docs int_eor_contracts__contract_tags %}
Tags existing at contract-level
{% enddocs %}

{% docs int_eor_contracts__count_deposits %}
Count of total deposits associated with the contract.
{% enddocs %}

{% docs int_eor_contracts__eor_type %}
Type of EOR (Employer of Record).
{% enddocs %}

{% docs int_eor_contracts__eor_type_order %}
Order assigned based on EOR type. 0 = deel, 1 = partner, 2 = affiliate, 3 = exclusivity
{% enddocs %}

{% docs int_eor_contracts__has_adjs_to_approve %}
Flag indicating whether contract has adjustments (allowances) to approve.
{% enddocs %}

{% docs int_eor_contracts__has_fixed_adjustment_from_quote_flow %}
Flag indicating whether contract has fixed adjustments (allowances) from its quote flow
{% enddocs %}

{% docs int_eor_contracts__has_mobility_management_fee_revenue %}
Flag indicating if contract generates revenue from Mobility Management Fees
{% enddocs %}

{% docs int_eor_contracts__has_mobility_revenue %}
Flag indicating if contract generates revenue from Mobility
{% enddocs %}

{% docs int_eor_contracts__has_nonoptional_missing_contract_requirements %}
Flag indicating if contract has missing contract requirements that are non-optional
{% enddocs %}

{% docs int_eor_contracts__has_termination_requested_during_probation_period %}
Flag indicating whether termination was requested during the probation period.
{% enddocs %}

{% docs int_eor_contracts__invoice_updated_after_15th %}
Flag indicating if the latest invoice for the contract was updated after the 15th of the month
{% enddocs %}

{% docs int_eor_contracts__invoice_updated_after_25th %}
Flag indicating if the last invoice for the contract was updated after the 25th of the month
{% enddocs %}

{% docs int_eor_contracts__is_active_payslip %}
Flag indicating if the contract currently has at least one active payslip
{% enddocs %}

{% docs int_eor_contracts__is_deel_covered_country %}
Flag indicating if the EOR entity is a Deel entity in the same country as the contract's employment country
{% enddocs %}

{% docs int_eor_contracts__is_employment_country_different_from_nationality %}
Flag indicating if contract's employment country is different from the employee's nationality
{% enddocs %}

{% docs int_eor_contracts__is_enrolled_to_healthcare_benefit %}
Flag (T/F) indicating if employee is currently enrolled to a healthcare benefit
{% enddocs %}

{% docs int_eor_contracts__is_enrolled_to_life_benefit %}
Flag (T/F) indicating if employee is currently enrolled to a life insurance benefit
{% enddocs %}

{% docs int_eor_contracts__is_enrolled_to_meal_voucher_benefit %}
Flag (T/F) indicating if employee is currently enrolled to a meal voucher benefit
{% enddocs %}

{% docs int_eor_contracts__is_enrolled_to_pension_benefit %}
Flag (T/F) indicating if employee is currently enrolled to a pension benefit
{% enddocs %}

{% docs int_eor_contracts__is_i9_section_2_approved %}
Flag indiciating if I9 Section 2 form has been approved
{% enddocs %}

{% docs int_eor_contracts__is_job_scope_and_title_from_template %}
Flag indicating if job scope was filled via a pre-existing template
{% enddocs %}

{% docs int_eor_contracts__is_org_first_eor_contract_created %}
Flag indicating if the contract is its organization's first EOR contract created.
{% enddocs %}

{% docs int_eor_contracts__is_org_first_eor_contract_onboarded %}
Flag indicating if the contract is its organization's first EOR contract that completed onboarding
{% enddocs %}

{% docs int_eor_contracts__is_new_eor_organization %}
Flag indicating if the contract was created after any other contract was onboarded for the same client.
{% enddocs %}

{% docs int_eor_contracts__is_probable_fake_quote %}
Flag indicating if EOR contract is most likely a fake quote. Not expected to be 100% accurate.
{% enddocs %}

{% docs int_eor_contracts__is_tenure_shorter_than_6_months %}
Flag indicating if the tenure is shorter than 6 months
{% enddocs %}

{% docs int_eor_contracts__onboarding_has_more_than_one_employee_agreement_sent %}
T/F - Indicates if more than one employee agreement has been sent.
{% enddocs %}

{% docs int_eor_contracts__onboarding_is_cancelled %}
T/F - Indicates if the onboarding is cancelled.
{% enddocs %}

{% docs int_eor_contracts__org_first_eor_contract_created_at %}
Timestamp when the contract's organization created its first EOR contract.
{% enddocs %}

{% docs int_eor_contracts__org_first_eor_contract_onboarded_at %}
Timestamp when the contract's organization had its first EOR contract onboarding completed
{% enddocs %}

{% docs int_eor_contracts__organization_tags %}
Tags existing at the contract's organization-level
{% enddocs %}

{% docs int_eor_contracts__profile_tags %}
Tags existing at the contract's profile-level
{% enddocs %}

{% docs int_eor_contracts__step_additional_details_completed_at %}
Timestamp when step_additional_details was completed.
{% enddocs %}

{% docs int_eor_contracts__step_bank_details_completed_at %}
Timestamp when step_bank_details was completed.
{% enddocs %}

{% docs int_eor_contracts__step_compliance_docs_completed_at %}
Timestamp when step_compliance_docs was completed.
{% enddocs %}

{% docs int_eor_contracts__step_deposit_completed_at %}
Timestamp when step_deposit was completed.
{% enddocs %}

{% docs int_eor_contracts__step_sexual_harassment_training_completed_at %}
Timestamp when step_sexual_harassment was completed.
{% enddocs %}

{% docs int_eor_contracts__step_sign_contract_completed_at %}
Timestamp when step_sign_contract was completed.
{% enddocs %}

{% docs int_eor_contracts__step_sign_up_completed_at %}
Timestamp when step_sign_up was completed.
{% enddocs %}

{% docs int_eor_contracts__step_signing_bonus_completed_at %}
Timestamp when step_signing_bonus was completed.
{% enddocs %}

{% docs int_eor_contracts__step_verify_your_identity %}
Identity verification step in the onboarding process
{% enddocs %}

{% docs int_eor_contracts__step_verify_your_identity_completed_at %}
Timestamp when step_verify_your_identity was completed.
{% enddocs %}

{% docs int_eor_contracts__total_active_payslips %}
Total number of active payslips
{% enddocs %}

{% docs int_eor_contracts__total_active_payslips_approved %}
Total number of approved active payslips
{% enddocs %}

{% docs int_eor_contracts__total_active_payslips_pending_approval %}
Total number of active payslips pending approval
{% enddocs %}

{% docs int_eor_contracts__total_monthly_allowance %}
Total recurring monthly allowance received in contract currency.
{% enddocs %}

{% docs int_eor_contracts__total_non_recurring_allowance %}
Total non-recurring (one-off) allowance ever received in contract currency.
{% enddocs %}

{% docs int_eor_contracts__was_job_title_or_scope_edited_by_deel_employee %}
Boolean indicating if job title/description was edited by an internal Deel employee to validate quote.
{% enddocs %}

{% docs int_eor_contracts__invitation_sent_at %}
Timestamp when email invitation was sent to employee
{% enddocs %}

{% docs int_eor_contracts__is_from_draft_quote %}
Flag indicating whether the contract was created from a pre-existing draft quote
{% enddocs %}

{% docs int_eor_contracts__eor_expected_pay_date %}
Date EOR contract expect to be paid. It is considering the regular cycle end date as the pay date 
{% enddocs %}

{% docs int_eor_contracts__ea_template_id %}
ID of template used for contract EA. Can be used to join to eor_contract_templates table.
{% enddocs %}

{% docs int_eor_contracts__quote_requested_at_final %}
Timestamp when quote was requested
{% enddocs %}

{% docs int_eor_contracts__is_quote_from_draft %}
Boolean indicating if quote was created from a pre-existing draft
{% enddocs %}

{% docs int_eor_contracts__first_offboarding_calculator_usage_at %}
Timestamp when the client first used the offboarding calculator for the contract.
{% enddocs %}

{% docs int_eor_contracts__is_offboarding_calculator_used_before_termination %}
Flag indicating if client used the offboarding calculator for the contract before creating a termination. 
This is null if the contract does not have a corresponding termination.
{% enddocs %}

{% docs int_eor_contracts__first_used_offboarding_assistant_to_end_contract_at %}
Timestamp when the client first used the Offboarding Assistant "Request Contract End" action for this contract
{% enddocs %}

{% docs int_eor_contracts__is_offboarding_assistant_used_to_request_termination %}
Flag indicating if client used the offboarding assistant "request contract end" action for the contract before creating a termination. 
This is null if the contract does not have a corresponding termination.
{% enddocs %}

{% docs int_eor_contracts__is_offboarding_tool_used_before_termination %}
Flag indicating if client used an offboarding tool before terminating this contract. This can be the cost calculator or the offboarding assistant.
This is null if the contract does not have a corresponding termination.
{% enddocs %}

{% docs int_eor_contracts__count_cancelled_terminations %}
Number of cancelled terminations of the EOR contract
{% enddocs %}

