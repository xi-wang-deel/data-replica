# stg_deel_public__eor_contracts

{% docs stg_deel_public__eor_contracts__eor_contract_id %}
Primary key for EOR contract.
An EOR contract is a representation of two distinct contracts: one between the client and Deel, and one between the employee and Deel.
{% enddocs %}

{% docs stg_deel_public__eor_contracts__contract_id %}
Link to contracts table where contract_type = 'eor'
{% enddocs %}

{% docs stg_deel_public__eor_contracts__employee_contract_id %}
Link to contracts table where contract_type = 'employee'. ID of contract between EOR (usually Deel) and employee
{% enddocs %}

{% docs stg_deel_public__eor_contracts__employee_profile_id %}
Link to profile table for the profile of the eor employee.
{% enddocs %}

{% docs stg_deel_public__eor_contracts__eor_id %}
Unique identifier of the Employer of Record (usually Deel). 
Link to eors table
{% enddocs %}

{% docs stg_deel_public__eor_contracts__country_data_version_id %}
ID representing the version of country-specific data for the contract.
{% enddocs %}

{% docs stg_deel_public__eor_contracts__refund_client_method_id %}
ID of a deposit refund method selected by a client. Link to client methods table
{% enddocs %}

{% docs stg_deel_public__eor_contracts__eor_employment_country %}
Country of employment
{% enddocs %}

{% docs stg_deel_public__eor_contracts__employment_state %}
State of employment
{% enddocs %}

{% docs stg_deel_public__eor_contracts__quote_rejection_reason %}
Reason for rejecting the EOR quote
{% enddocs %}

{% docs stg_deel_public__eor_contracts__created_date_category %}
Date in 'yyyy-mm-dd' format if contract was created less than 30 days ago, otherwise it returns '30 days +'
{% enddocs %}

{% docs stg_deel_public__eor_contracts__quote %}
Quote pdf file name
{% enddocs %}

{% docs stg_deel_public__eor_contracts__ea_request_changes_reason %}
Reason why client rejected/requested changes to employee agreement
{% enddocs %}

{% docs stg_deel_public__eor_contracts__ending_type %}
TO BE DEPRECATED. Old termination field
{% enddocs %}

{% docs stg_deel_public__eor_contracts__ending_info_reason %}
TO BE DEPRECATED. Old termination field
{% enddocs %}

{% docs stg_deel_public__eor_contracts__ending_approval_status %}
TO BE DEPRECATED. Old termination field
{% enddocs %}

{% docs stg_deel_public__eor_contracts__cancellation_reason %}
A broad reason for contract onboarding cancellation.
{% enddocs %}

{% docs stg_deel_public__eor_contracts__cancellation_message %}
A detailed reasoning (free text) behind contract onboarding cancellation.
{% enddocs %}

{% docs stg_deel_public__eor_contracts__first_month_employer_cost %}
Client's cost amount in the first month of employment.
{% enddocs %}

{% docs stg_deel_public__eor_contracts__first_month_salary %}
Initial salary amount for the first month
{% enddocs %}

{% docs stg_deel_public__eor_contracts__signing_bonus %}
Signing bonus amount.
{% enddocs %}

{% docs stg_deel_public__eor_contracts__deposit_months %}
Months of salary held as deposit
{% enddocs %}

{% docs stg_deel_public__eor_contracts__time_quote_responded_to_client_signs_msa_hours %}
Hours between the time Deel responded to the quote (i.e. Deel signed the contract with Client) and the time the Client signed the MSA
{% enddocs %}

{% docs stg_deel_public__eor_contracts__has_work_visa %}
Contract details section: Needs a work visa?
{% enddocs %}

{% docs stg_deel_public__eor_contracts__is_ea_review_enabled %}
Is employee agreement review flow enabled for this eor contract
{% enddocs %}

{% docs stg_deel_public__eor_contracts__is_fx_contract %}
Determines whether the contract has foreign currency
{% enddocs %}

{% docs stg_deel_public__eor_contracts__is_auto_quote_validation_passed %}
Flag indicating if automatic quote validation passed
{% enddocs %}

{% docs stg_deel_public__eor_contracts__is_registered_by_icp %}
Flag showing if ICP registered employee in payroll software
{% enddocs %}

{% docs stg_deel_public__eor_contracts__was_migrated_to_gp %}
Flag indicating if EOR contracts was migrated to Global Payroll
{% enddocs %}

{% docs stg_deel_public__eor_contracts__payroll_eligible %}
Flag indicating if contract is eligible for payroll. Typically TRUE when contract is fully-countersigned and active
{% enddocs %}

{% docs stg_deel_public__eor_contracts__is_employee_onboarding_delayed %}
Determines if the invite for employee onboarding should be dispatch manually.
{% enddocs %}

{% docs stg_deel_public__eor_contracts__is_early_invoice_enabled %}
Flag indicating if early invoicing is enabled for the EOR contract. Flag is enabled at an organization-level.
{% enddocs %}

{% docs stg_deel_public__eor_contracts__is_consultant_contract %}
Determines whether EOR is employed by Deel to provide consultancy services to the client.
{% enddocs %}

{% docs stg_deel_public__eor_contracts__created_at %}
Timestamp of a EOR quote creation date - date when quote was requested.
{% enddocs %}

{% docs stg_deel_public__eor_contracts__eor_contract_updated_at %}
Timestamp when the EOR contract was last updated
{% enddocs %}

{% docs stg_deel_public__eor_contracts__quote_requested_at %}
TO BE DEPRECATED - incomplete data. Correct date is in created_at dimension
{% enddocs %}

{% docs stg_deel_public__eor_contracts__start_date %}
Raw start date of the EOR Contract, first set upon creation.
Does not always account for revisions in SOW / Employment Terms.
{% enddocs %}

{% docs stg_deel_public__eor_contracts__exclusivity_end %}
End date of exclusivity with deel (1 free employee for a year), if applicable. After this date the full management fee will be charged.
{% enddocs %}

{% docs stg_deel_public__eor_contracts__ending_approved_at %}
TO BE DEPRECATED. Old termination field
{% enddocs %}

{% docs stg_deel_public__eor_contracts__end_date_confirmed_at %}
TO BE DEPRECATED. Old termination field
{% enddocs %}

{% docs stg_deel_public__eor_contracts__ending_documents_confirmed_at %}
TO BE DEPRECATED. Old termination field
{% enddocs %}

{% docs stg_deel_public__eor_contracts__ending_final_payment_confirmed_at %}
TO BE DEPRECATED. Old termination field
{% enddocs %}

{% docs stg_deel_public__eor_contracts__proof_of_work_expiration_date %}
Expiration date of Proof of Work if it was accepted with expiration date.
{% enddocs %}

{% docs stg_deel_public__eor_contracts__quote_responded_at %}
TO BE DEPRECATED - incomplete data
{% enddocs %}

{% docs stg_deel_public__eor_contracts__ea_client_reviewed_at %}
Timestamp when client reviewed employee agreement
{% enddocs %}

{% docs stg_deel_public__eor_contracts__registered_by_icp_at %}
Date setup when ICP registered the employee in payroll software
{% enddocs %}

{% docs stg_deel_public__eor_contracts__migrated_to_gp_at %}
Timestamp when EOR contract was migrated to Global Payroll
{% enddocs %}

{% docs stg_deel_public__eor_contracts__health_plan_id %}
Link to healthplan table
{% enddocs %}

{% docs stg_deel_public__eor_contracts__refund_method_id %}
Link to refund method table
{% enddocs %}

{% docs stg_deel_public__eor_contracts__resignation_letter_template_id %}
Link to profile table
{% enddocs %}

{% docs stg_deel_public__eor_contracts__quote_start_date %}
Start date for quote
{% enddocs %}

{% docs stg_deel_public__eor_contracts__sign_fees %}
Fees for signing
{% enddocs %}

{% docs stg_deel_public__eor_contracts__data %}
Miscellaneous data pertaining to the EOR Contract
{% enddocs %}

{% docs stg_deel_public__eor_contracts__ending_additional_info %}
To be deprecated: Old termination field
{% enddocs %}

{% docs stg_deel_public__eor_contracts__completed_onboarding %}
Indicates if the contract has completed onboarding
{% enddocs %}

{% docs stg_deel_public__eor_contracts__resignation_letter_attachment %}
Resignation letter attachment
{% enddocs %}

{% docs stg_deel_public__eor_contracts__resignation_letter_signature %}
Signature on resignation letter
{% enddocs %}

{% docs stg_deel_public__eor_contracts__resignation_letter_signed_at %}
Timestamp when resignation letter was signed
{% enddocs %}

{% docs stg_deel_public__eor_contracts__refunded_off_platform_at %}
Timestamp when deposit was refunded off platform
{% enddocs %}

{% docs stg_deel_public__eor_contracts__resubmitted_at %}
Timestamp when contract was resubmitted
{% enddocs %}

{% docs stg_deel_public__eor_contracts__seniority_date %}
Applicable only to EORs that are transferred. Transfer settings must be enabled on Deel Engine for the respective country. The seniority date is the original start date.
{% enddocs %}

{% docs stg_deel_public__eor_contracts__origin %}
Inidicates whether or not EOR Contract was created through the link in the EOR Cost Calculator.
{% enddocs %}

{% docs stg_deel_public__eor_contracts__work_arrangement %}
This column specifies the work arrangement type (e.g., REMOTE, ON_SITE_OR_HYBRID)
{% enddocs %}

{% docs stg_deel_public__eor_contracts__work_arrangement_description %}
This column provides a description of the work arrangement, with a maximum length of 1000 characters
{% enddocs %}

{% docs stg_deel_public__eor_contracts__ea_template_instance_id %}
Unique identifier of the instance of the EA Template used for the contract
{% enddocs %}

{% docs stg_deel_public__eor_contracts__employee_agreement_sent_at %}
Indicates when EA (Employee Agreement) was sent and available for signing
{% enddocs %}

{% docs stg_deel_public__eor_contracts__offer_letter_id %}
ID of Offer Letter, to join to offer_letters table
{% enddocs %}