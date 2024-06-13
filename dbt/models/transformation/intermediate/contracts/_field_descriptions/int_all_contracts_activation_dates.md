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
