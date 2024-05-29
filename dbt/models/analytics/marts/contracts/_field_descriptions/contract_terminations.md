

# contract_terminations

{% docs contract_terminations__contract_id %}
Numerical contract D from Deel platform
{% enddocs %}

{% docs contract_terminations__contract_termination_id %}
Numerical ID for the table record
{% enddocs %}

{% docs contract_terminations__initiated_by_profile_id %}
Profile ID of the user who started the termination
{% enddocs %}

{% docs contract_terminations__organization_id %}
Numberical ID of the organization
{% enddocs %}

{% docs contract_terminations__termination_reason_id %}
Id for the termination reason
{% enddocs %}

{% docs contract_terminations__contract_type %}
Type of contract (payg tasks, time based, etc.)
{% enddocs %}

{% docs contract_terminations__contract_type_group %}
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

{% docs contract_terminations__description %}
Contract description
{% enddocs %}

{% docs contract_terminations__frequency %}
frequency of termination reason (COMMON, MOST_COMMON, LESS_COMMON)
{% enddocs %}

{% docs contract_terminations__initiated_by_side %}
CONTRACTOR | CLIENT - side who initiate termination
{% enddocs %}

{% docs contract_terminations__is_addressable %}
True if the IC termination is addressable
{% enddocs %}

{% docs contract_terminations__termination_reason %}
name of termination reason
{% enddocs %}

{% docs contract_terminations__termination_type %}
type of termination reason (BOTH, CLIENT, CONTRACTOR)
{% enddocs %}

{% docs contract_terminations__created_at %}
timestamp for the last time the record was created
{% enddocs %}

{% docs contract_terminations__updated_at %}
timestamp for the last time the record was updated
{% enddocs %}
