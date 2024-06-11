# stg_deel_public__eor_contracts

{% docs deel_public_eor_contracts__eor_contract_id %}
Primary key for eor contract
{% enddocs %}

{% docs deel_public_eor_contracts__employee_contract_id %}
Link to contracts table for contract between EOR entity (usually Deel) and employee.
Can be joined to contract_id where contract_type = 'employee'.
{% enddocs %}

{% docs deel_public_eor_contracts__employee_profile_id %}
Link to profile table
{% enddocs %}

{% docs deel_public_eor_contracts__health_plan_id %}
Link to healthplan table
{% enddocs %}

{% docs deel_public_eor_contracts__contract_id %}
Link to contracts table for contract between EOR entity (usually Deel) and client. 
Can be joined to contract_id where contract_type = 'eor'.
{% enddocs %}

{% docs deel_public_eor_contracts__eor_id %}
Link to eors table
{% enddocs %}

{% docs deel_public_eor_contracts__refund_method_id %}
Link to refund method table
{% enddocs %}

{% docs deel_public_eor_contracts__resignation_letter_template_id %}
Link to profile table
{% enddocs %}

{% docs deel_public_eor_contracts__quote_requested_at %}
Date quote was requested
{% enddocs %}

{% docs deel_public_eor_contracts__quote_responded_at %}
Date quote was responded to
{% enddocs %}

{% docs deel_public_eor_contracts__start_date %}
Start date of the eor contracts
{% enddocs %}

{% docs deel_public_eor_contracts__exclusivity_end %}
End date of exclusivity with deel (1 free employee for a year), if applicable
{% enddocs %}

{% docs deel_public_eor_contracts__eor_employment_country %}
Country of employment
{% enddocs %}

{% docs deel_public_eor_contracts__employment_state %}
State of employment
{% enddocs %}

{% docs deel_public_eor_contracts__first_month_employer_cost %}
Initial cost to client
{% enddocs %}

{% docs deel_public_eor_contracts__first_month_salary %}
Initial salary amount for the first month
{% enddocs %}

{% docs deel_public_eor_contracts__signing_bonus %}
Signing bonus
{% enddocs %}

{% docs deel_public_eor_contracts__deposit_months %}
Months of salary held as deposit
{% enddocs %}

{% docs deel_public_eor_contracts__has_work_visa %}
Does the employee have a work visa
{% enddocs %}

{% docs deel_public_eor_contracts__was_migrated_to_gp %}
Flag indicating if EOR contracts was migrated to Global Payroll
{% enddocs %}

{% docs deel_public_eor_contracts__quote %}
Name of quote pdf provided
{% enddocs %}

{% docs deel_public_eor_contracts__eor_contract_created_at %}
Date of transaction
{% enddocs %}

{% docs deel_public_eor_contracts__eor_contract_updated_at %}
Date transaction row was last updated
{% enddocs %}

{% docs deel_public_eor_contracts__quote_start_date %}
Start date for quote
{% enddocs %}

{% docs deel_public_eor_contracts__sign_fees %}
{% enddocs %}

{% docs deel_public_eor_contracts__data %}
{% enddocs %}

{% docs deel_public_eor_contracts__ending_type %}
Old termination field
{% enddocs %}

{% docs deel_public_eor_contracts__ending_additional_info %}
Old termination field
{% enddocs %}

{% docs deel_public_eor_contracts__ending_approval_status %}
Old termination field
{% enddocs %}

{% docs deel_public_eor_contracts__ending_approved_at %}
Old termination field
{% enddocs %}

{% docs deel_public_eor_contracts__end_date_confirmed_at %}
Old termination field
{% enddocs %}

{% docs deel_public_eor_contracts__ending_documents_confirmed_at %}
Old termination field
{% enddocs %}

{% docs deel_public_eor_contracts__ending_final_payment_confirmed_at %}
Old termination field
{% enddocs %}

{% docs deel_public_eor_contracts__completed_onboarding %}
{% enddocs %}

{% docs deel_public_eor_contracts__payroll_eligible %}
{% enddocs %}

{% docs deel_public_eor_contracts__resignation_letteratt_achment %}
{% enddocs %}

{% docs deel_public_eor_contracts__resignation_letter_signature %}
{% enddocs %}

{% docs deel_public_eor_contracts__resignation_letter_signed_at %}
{% enddocs %}

{% docs deel_public_eor_contracts__refunded_off_platform_at %}
Timestamp when deposit was refunded off platform
{% enddocs %}

{% docs deel_public_eor_contracts__resubmitted_at %}
Timestamp when contract was resubmitted
{% enddocs %}