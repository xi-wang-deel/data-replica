# int_contract_milestone_dates

{% docs int_contract_milestone_dates__contract_oid %}
Contract_oid from contracts table
{% enddocs %}

{% docs int_contract_milestone_dates__contract_id %}
Contract_id from contracts table
{% enddocs %}

{% docs int_contract_milestone_dates__contract_type_group %}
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

{% docs int_contract_milestone_dates__contract_type_main %}
Main contract type:
1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
2. EOR
3. GP
4. HRIS
5. PEO
6. CMOD
{% enddocs %}

{% docs int_contract_milestone_dates__activated_at %}
Timestamp where the contract becomes active (activation logic is different for each contract type)
{% enddocs %}

{% docs int_contract_milestone_dates__deactivated_at %}
Timestamp where the contract becomes deactive (deactivation logic is different for each contract type)
{% enddocs %}

{% docs int_contract_milestone_dates__is_active_now %}
Boolean showing whether the contract is currently active or not
{% enddocs %}

{% docs int_contract_milestone_dates__first_work_date %} 
Date when the employment starts
{% enddocs %}

{% docs int_contract_milestone_dates__expected_end_date %} 
Date when the employment is expected to end
{% enddocs %}

{% docs int_contract_milestone_dates__actual_end_date %} 
Date when the employment ends
{% enddocs %}

{% docs int_contract_milestone_dates__end_date %} 
Date when the employment ends. In case of missing the end date, the expected end date will be stored
{% enddocs %}

{% docs int_contract_milestone_dates__created_at %} 
Date when contract was created.
{% enddocs %}

{% docs int_contract_milestone_dates__worker_signed_at %} 
Date when worker signed the contract.
{% enddocs %}

{% docs int_contract_milestone_dates__client_signed_at %} 
Date when client signed the contract.
{% enddocs %}

{% docs int_contract_milestone_dates__last_work_date %} 
Date when the employment finsihes. Only available for hris and gp contracts.
{% enddocs %}

