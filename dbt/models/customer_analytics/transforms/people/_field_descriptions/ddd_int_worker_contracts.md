# ddd_int_worker_contracts

{% docs ddd_int_worker_contracts__contract_category %}
Contract Type. Possible values are: 

independent_contractor
contractor_of_record
eor (Employer of Record)
global_payroll
hris_direct_employee
hris_independent_contractor
peo (Professional Employer Organization)
{% enddocs %}

{% docs ddd_int_worker_contracts__description %}
Contract description
{% enddocs %}

{% docs ddd_int_worker_contracts__pdf %}
Name of Contract PDF
{% enddocs %}

{% docs ddd_int_worker_contracts__status %}
Current status of the Contract. Possible statuses include:

new - Contract has just been created. May apply to EOR quotes in draft
onboarding - Contract is currently in the onboarding process (e.g. pending document submissions)
waiting_for_employee_contract - Applies to EOR contracts; currently waiting for agreement to be signed between Employee and Deel -
waiting_for_contractor_sign - Waiting for signature from Independent Contractor
waiting_for_employee_sign - Waiting for signature from EOR or PEO Employee
waiting_for_hris_employee_sign - Waiting for signature from direct employee
waiting_for_eor_sign - Waiting for signature from the Employer of Record (typically a local Deel entity)
waiting_for_client_sign - Waiting for signature from the Deel client
waiting_for_provider_sign - Waiting for signature from Deel (applied to Contractor of Record contracts)
awaiting_deposit_payment - Waiting for deposit payment
under_review - Documents are currently under review
onboarded - Contract is fully-onboarded
in_progress - Contract is fully active. Some contracts may assume this status even before their first work date.
completed - Contract has been completed; End Date has lapsed.
user_cancelled - User cancelled the contract
cancelled - Contract is cancelled
rejected - Contract quote was rejected

{% enddocs %}

{% docs ddd_int_worker_contracts__created_at %}
When contract was created
{% enddocs %}

{% docs ddd_int_worker_contracts__end_date %}
The actual_end_date of the contract if actual end date is available. Otherwise, the expected_end_date of the contract.
{% enddocs %}

{% docs ddd_int_worker_contracts__on_deel_at %}
Date in which the contract was first on the Deel platform.
This date can be after the contract's first_work_date in the case of Global Payroll or HRIS contracts that were previously
managed outside of the Deel platform.
{% enddocs %}

{% docs ddd_int_worker_contracts__termination_end_date %}
Contract's final termination date.
This may be a future date if the contract already has an in-progress termination that is expected to be effective in the future.
{% enddocs %}

{% docs ddd_int_worker_contracts__is_contract_active %}
Boolean indicating whether or not contract is currently active, i.e. the contract has started and has not yet ended.
{% enddocs %}

{% docs ddd_int_worker_contracts__contract_type %}
Specific type of contract. Refer to contract_category for broader categories of contracts (e.g. independent_contractor, eor, etc.)
{% enddocs %}

{% docs ddd_int_worker_contracts__hris_employment_id %}
ID corresponding to the currently-active employment terms linked to the contract.
This can be joined to worker_employment_terms, indicating where fields such as compensation are retrieved.
{% enddocs %}

{% docs ddd_int_worker_contracts__group_name %}
Name of the group that the Worker's contract is in. Groups can be created by a client to organize workers by team, type, or other classification.
{% enddocs %}

{% docs ddd_int_worker_contracts__has_withdrawal_or_payment_method %}
Flag indicating if worker has added a withdrawal method
{% enddocs %}

{% docs ddd_int_worker_contracts__termination_notice_days %}
Notice Days of contract
{% enddocs %}

{% docs ddd_int_worker_contracts__next_payment_due_date %}
Due date of the contract's next payment
{% enddocs %}

{% docs ddd_int_worker_contracts__remaining_days_until_final_payment %}
Remaining days until final payment for the contract
{% enddocs %}

{% docs ddd_int_worker_contracts__final_cycle_start_date %}
Start date of contract's final payment cycle
{% enddocs %}

{% docs ddd_int_worker_contracts__final_cycle_end_date %}
End date of contract's final payment cycle
{% enddocs %}

