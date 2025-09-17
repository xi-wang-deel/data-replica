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
Boolean flag to identify if contract is an IC shielded (COR). Shielded contracts can not be downgraded to normal contracts.
{% enddocs %}

{% docs int_contracts__ic_is_premium_active%}
Boolean flag to identify if the contract has active premium at the moment. Only ic contracts can have premium.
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
Boolean flag to identify if the contract has pending work statement.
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

{% docs int_contracts__has_misclassification_signal %}
Boolean flag to identify if contract has a missclassification signal.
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
Boolean flag to identify if worker has work visa from contract object. Valid for eor and gp contracts.
{% enddocs %}

{% docs int_contracts__has_mobility_management_fee_subscription %} 
Indicates if a contract has a subscription in mobility.subscriptions
{% enddocs %}

{% docs int_contracts__has_immigration_revenue %} 
The has_immigration_revenue field is a boolean that indicates whether a contract has generated immigration-related revenue, based on its presence in the int_mobility_revenues model.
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
Currency chosen during contract creation for the term of employment to receive the money.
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
Payment cycle scale of the contract (one of monthly, weekly, biweekly, semimonthly).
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

{% docs int_contracts__compensation_effective_date %} 
The first date on which the employment contract takes effect. It is null for HRIS contract type and missing contracts
{% enddocs %}

{% docs int_contracts__ic_client_invited_at %} 
Timestamp of the last invitation sent by the creator of the contract (contractor) to the other signing party (client)
{% enddocs %}

{% docs int_contracts__eor_start_date_buffer %}
Country-scoped buffer for start date of eor employee. 
This is the number of days added to the start date of the employee to account for additional necessary processes like visa approval.
{% enddocs %}

{% docs int_contracts__last_status_updated_at %}
Timestamp of last update of contract.status field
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
Type of the last line item from hourly report table
{% enddocs %}

{% docs int_contracts__hourly_report_status %}
Status of the last line item from hourly report table
{% enddocs %}

{% docs int_contracts__latest_hourly_report_reported_at %}
When the last line item was reported in hourly report table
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
Status of the last cdd1 screening
{% enddocs %}

{% docs int_contracts__cdd2_created_at %}
Timestamp of creation of the cdd1 screening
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

{% docs int_contracts__has_coworking_accesses_active %}
Shows whether there is any coworking access active related to this contract
{% enddocs %}

{% docs int_contracts__has_provided_equipment_active %}
Shows whether there is any active provided equipment related to this contract
{% enddocs %}

{% docs int_contracts__worker_profile_id %}
This is the profile id that corresponds to the contractor_profile_id of the relevant contract.
For eor contracts, this shows the contractor_profile_id of the corresponding employee contract
{% enddocs %}

{% docs int_contracts__organization_country_code %}
2 letter org country code
{% enddocs %}

{% docs int_contracts__org_country_official_name %}
Official name of the billing organization country
{% enddocs %}

{% docs int_contracts__org_country_deel_region %}
Region the billing organization country is in, as defined by the RevOps team
{% enddocs %}

{% docs int_contracts__org_country_sub_region %}
Sub-region the billing organization country is in, as defined by the RevOps team
{% enddocs %}

{% docs int_contracts__org_country_id %}
Numeric ID of the billing organization country
{% enddocs %}

{% docs int_contracts__org_country_common_name %}
Common name of the billing organization country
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
2 letter client (profile_type = client) country code
{% enddocs %}

{% docs int_contracts__client_deel_region %}
Region the client (profile_type = client) country is in, as defined by the RevOps team
{% enddocs %}

{% docs int_contracts__client_sub_region %}
Sub-region the client (profile_type = client) country is in, as defined by the RevOps team
{% enddocs %}

{% docs int_contracts__client_country_id %}
Numeric ID of the client (profile_type = client) country
{% enddocs %}

{% docs int_contracts__worker_country_full_name %}
Full name of the worker country
{% enddocs %}

{% docs int_contracts__client_country_full_name %}
Full name of the client (profile_type = client) country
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

{% docs int_contracts__csm_manager_email %}
Csm's manager email
{% enddocs %}

{% docs int_contracts__csm_senior_manager_name %}
Csm's senior manager name
{% enddocs %}

{% docs int_contracts__csm_senior_manager_email %}
Csm's senior manager name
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
TRUE for US Payroll (USP) contracts, also called Embedded Payroll. 
USP is not a type of contract in itself, it is a global payroll contract, but with specificities of the payroll process
{% enddocs %}

{% docs int_contracts__unique_months_generating_revenue %}
Number of unique months the contract generates revenue
{% enddocs %}

{% docs int_contracts__avg_monthly_revenue %}
Average monthly revenue of the contract. Total revenue divided by number of unique months the contract generates revenue
{% enddocs %}

{% docs int_contracts__avg_monthly_saas_revenue_last_6_months %}
Average monthly SaaS revenue of the contract in the last 6 closed months. Total revenue divided by number of unique months the contract generates revenue in the last 6 closed calendar months
{% enddocs %}

{% docs int_contracts__total_revenue %}
Total revenue generated by the contract.
{% enddocs %}

{% docs int_contracts__first_revenue_date %}
Date that the first revenue is recorded for the contract.
{% enddocs %}

{% docs int_contracts__worker_signature %}
Signature of the worker.
{% enddocs %}

{% docs int_contracts__employment_country %}
Country of the employment of the contract. Only valid for eors.
{% enddocs %}

{% docs int_contracts__has_termination_details %}
Flag indicating if the contract has had a termination initiated
{% enddocs %}

{% docs int_contracts__time_from_client_entity_to_contract_creation_days %}
Days between the creation of the client's legal entity and the creation of the contract
{% enddocs %}

{% docs int_contracts__was_terminated_before_activation %}
Flag indicating if the contract's termination date occurred before its creation/activation date.
This typically happens when a terminated contract was migrated to Deel HRIS.
{% enddocs %}

{% docs int_contracts__eor_has_mobility_management_fee_revenue %}
Flag indicating if contract generates revenue from Mobility Management Fees. Only valid for eor contracts
{% enddocs %}

{% docs int_contracts__payroll_legal_entity_id %}
Unique ID of the legal entity handling the payroll for this contract. 
For GP contracts, this is the client_legal_entity_id. 
For EOR contracts, this is the eor_legal_entity_id.
{% enddocs %}

{% docs int_contracts__contract_fields_skip_reasons %}
Reasons to skip the fields during contract creation flow entered in the admin platform.
{% enddocs %}

{% docs int_contracts__is_currently_draft %}
Flag indicating if the contract is currently in draft. It is the case if the contract is in 
stg_deel_public__draft_contracts model
{% enddocs %}

{% docs int_contracts__is_abandoned_contract %}
Flag indicating if the contract is abandoned. It is the case if the contract is in 
stg_deel_public__abandoned_contracts model
{% enddocs %}

{% docs int_contracts_eor_has_work_visa %}
Indicates if eor contract has work visa associated with it
{% enddocs %}

{% docs int_contracts__ic_is_multirate_active %}
Flag indicating if the ic contract has a multi rate nature active at the moment
{% enddocs %}

{% docs int_contracts__eor_expected_pay_date %}
Date EOR contract expect to be paid. It is considering the regular cycle end date as the pay date 
{% enddocs %}

{% docs int_contracts__is_created_through_contract_transition_flow %}
Shows true if the given contract was initiated using the contract transition feature.
{% enddocs %}

{% docs int_contracts__is_initiating_contract_of_transition_flow %}
Shows true if the given contract was the old contract initiating a transition to different contract type using the contract transition feature.
{% enddocs %}

{% docs int_contracts__ic_is_used_in_line_item_approval_framework %}
Shows true if the given contract had line items that is using the new approval framework.
{% enddocs %}

{% docs int_contracts__ic_has_health_insurance %}
Shows true if the contract has ic health insurance attached to it.
{% enddocs %}

{% docs int_contracts__is_working_remotely %}
Shows true if the peo and eor worker is marked as remote/wfh or if the other worker types have residential country
that differs from contract owning legal entity country.
{% enddocs %}

{% docs int_contracts__is_visa_sponsored_by_deel %}
Whether or not the visa type is supported by deel
{% enddocs %}

{% docs int_contracts__worker_email %}
Worker's Email Address
{% enddocs %}

{% docs int_contracts__job_title %}
Raw job title
{% enddocs %}

{% docs int_contracts__shield_has_early_termination_mta %}
Shows true if the shielded (COR) contract has mutual agreement for early termination.
{% enddocs %}

{% docs int_contracts__is_likely_fake_contract %}
Flag indicating if contract is probably fake based on having hit one of the hard-coded rules
(i.e. containing at least one of the substrings "test", "TBD", "TBC", "sample", "example", "fake")
or 
based on whether the contract has been flagged as fake upon manual review.
{% enddocs %}

{% docs int_contracts__is_deel_internal_worker %}
Flag indicating if contract is from a deel internal worker or not
{% enddocs %}

{% docs int_contracts__is_contract_created_via_deel_talent %}
Flag indicating if the given contract is created for the candidate sourced through the Deel Talent (vms) flow.
{% enddocs %}

{% docs int_contracts__worker_name_birthdate_id %}
Generated person identifier based on first and last name and birth date. This can be used to identify the person across different organizations 
even when the hris_profile_id, user_id, profile_id changes.
{% enddocs %}

{% docs int_contracts__rank_of_contract %}
Rank of contracts per worker_name_birthdate_id based on the activation date of the contracts.
{% enddocs %}

{% docs int_contracts__count_equity_tax_events_by_client %}
Number of equity tax events created by the client per given contract.
{% enddocs %}

{% docs base_organization__count_equity_tax_events_by_deel_admin %}
Number of equity tax events created by Deel admin per given contract.
{% enddocs %}

{% docs int_contracts__is_healthcare_benefit_offered %}
Flag (T/F) indicating if healthcare benefit was ever offered to an employee, empty for IC and PEO contracts
{% enddocs %}

{% docs int_contracts__is_life_benefit_offered %}
Flag (T/F) indicating if life insurance benefit was ever offered to an employee, empty for IC and PEO contracts
{% enddocs %}

{% docs int_contracts__is_pension_benefit_offered %}
Flag (T/F) indicating if pension benefit was ever offered to an employee, empty for IC and PEO contracts
{% enddocs %}

{% docs int_contracts__is_meal_voucher_offered %}
Flag (T/F) indicating if meal voucher benefit was ever offered to an employee, empty for IC and PEO contracts
{% enddocs %}

{% docs int_contracts__is_fertility_benefit_offered %}
Flag (T/F) indicating if fertility benefit was ever offered to an employee, empty for IC and PEO contracts
{% enddocs %}

{% docs int_contracts__is_mental_health_benefit_offered %}
Flag (T/F) indicating if mental health benefit was ever offered to an employee, empty for IC and PEO contracts
{% enddocs %}

{% docs int_contracts__is_enrolled_to_healthcare_benefit %}
Flag (T/F) indicating if employee is currently enrolled to a healthcare benefit, empty for IC and PEO contracts
{% enddocs %}

{% docs int_contracts__is_enrolled_to_life_benefit %}
Flag (T/F) indicating if employee is currently enrolled to a life insurance benefit, empty for IC and PEO contracts
{% enddocs %}

{% docs int_contracts__is_enrolled_to_meal_voucher_benefit %}
Flag (T/F) indicating if employee is currently enrolled to a meal voucher benefit, empty for IC and PEO contracts
{% enddocs %}

{% docs int_contracts__is_enrolled_to_pension_benefit %}
Flag (T/F) indicating if employee is currently enrolled to a pension benefit, empty for IC and PEO contracts
{% enddocs %}

{% docs int_contracts__is_enrolled_to_mental_health_benefit %}
Flag (T/F) indicating if employee is currently enrolled to a mental health benefit, empty for IC and PEO contracts
{% enddocs %}

{% docs int_contracts__is_enrolled_to_fertility_benefit %}
Flag (T/F) indicating if employee is currently enrolled to a fertility benefit, empty for IC and PEO contracts
{% enddocs %}

{% docs int_contracts__is_healthcare_benefit_mandatory %}
Flag (T/F) indicating if healthcare benefit is mandatory for the employee, empty for IC and PEO contracts
{% enddocs %}

{% docs int_contracts__is_life_benefit_mandatory %}
Flag (T/F) indicating if life insurance benefit is mandatory for the employee, empty for IC and PEO contracts
{% enddocs %}

{% docs int_contracts__is_pension_benefit_mandatory %}
Flag (T/F) indicating if pension benefit is mandatory for the employee, empty for IC and PEO contracts
{% enddocs %}

{% docs int_contracts__is_meal_voucher_benefit_mandatory %}
Flag (T/F) indicating if meal voucher benefit is mandatory for the employee, empty for IC and PEO contracts
{% enddocs %}

{% docs int_contracts__is_fertility_benefit_mandatory %}
Flag (T/F) indicating if fertility benefit is mandatory for the employee, empty for IC and PEO contracts
{% enddocs %}

{% docs int_contracts__is_mental_health_benefit_mandatory %}
Flag (T/F) indicating if mental health benefit is mandatory for the employee, empty for IC and PEO contracts
{% enddocs %}

{% docs int_contracts__employment_country_common_name %}
Common name of employment country
{% enddocs %}

{% docs int_contracts__employment_country_full_name %}
full name of employment country
{% enddocs %}

{% docs int_contracts__employment_country_official_name %}
official name of employment country
{% enddocs %}

{% docs int_contracts__employment_country_deel_region %}
deel region of employment country
{% enddocs %}

{% docs int_contracts__employment_country_sub_region %}
sub region of employment country
{% enddocs %}

employment_country_deel_region

{% docs int_contracts__employment_state_final %}
final employment state
{% enddocs %}

{% docs int_contracts__org_first_payment_date %}
organizations first payment date
{% enddocs %}

{% docs int_contracts__salary_insight_evaluation_score %}
Full name of employment country
{% enddocs %}

{% docs int_contracts__is_contract_misclassification_assesment_eligible %}
Flag (T/F) indicating if contract is eligible for misclassification assessment
{% enddocs %}

{% docs int_contracts__client_last_login_at %}
Last login time of client
{% enddocs %}

{% docs int_contracts__is_dfs_contract %}
Flag indicating whether or not the contract is a DFS contract
{% enddocs %}