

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

{% docs int_ic_contract_terminations__is_eligible_for_rehire %}
Boolean indicating if the worker is eligible for being rehired
{% enddocs %}

{% docs int_ic_contract_terminations__extended_at %}
Timestamp when the contract termination date was extended.
{% enddocs %}

{% docs int_ic_contract_terminations__old_completion_plain_date %}
Old expected termination date before there was an extension made to the termination. 
{% enddocs %}
