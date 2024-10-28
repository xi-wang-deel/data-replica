# ddd_int_worker_contracts

{% docs ddd_int_worker_contracts__contract_type_main %}
Contract Type. Possible values are: 

ic = Individual Contributor
eor = Employer of Record
gp = Global Payroll
hris = HRIS Direct Employee
peo = Professional Employer Organization
cmod = Contractor Outside Deel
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
The actual end date of the contract if actual end date is available. Otherwise, the expected end date of the contract.
{% enddocs %}

{% docs ddd_int_worker_contracts__on_deel_at %}
Date in which the contract was first on the Deel platform
{% enddocs %}

{% docs ddd_int_worker_contracts__termination_end_date %}
Contract's final termination date
{% enddocs %}

{% docs ddd_int_worker_contracts__is_contract_active %}
Boolean indicating whether or not contract is currently active, i.e. the contract has started and has not yet ended.
{% enddocs %}