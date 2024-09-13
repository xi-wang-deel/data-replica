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

{% docs int_contract_milestone_dates__is_contract_created %}
Boolean indicating if the contract was created on a given date.
{% enddocs %}

{% docs int_contract_milestone_dates__is_worker_signature_completed_on_date %}
Boolean indicating if the contract was signed by the worker on a given date.
{% enddocs %}

{% docs int_contract_milestone_dates__is_client_signature_completed_on_date %}
Boolean indicating if the contract was signed by the client on a given date.
{% enddocs %}

{% docs int_contract_milestone_dates__invitation_date %}
Date when email invitation was sent to contract
{% enddocs %}

{% docs int_contract_milestone_dates__sign_up_date %}
Date when contract completed sign-up onboarding step
{% enddocs %}

{% docs int_contract_milestone_dates__additional_docs_submitted_date %}
Date when contract completed Additional Docs submission onboarding step
{% enddocs %}

{% docs int_contract_milestone_dates__compliance_docs_submitted_date %}
Date when contract completed Compliance docs submission onboarding step
{% enddocs %}

{% docs int_contract_milestone_dates__bank_details_completed_date %}
Date when contract completed Bank details submission onboarding step
{% enddocs %}

{% docs int_contract_milestone_dates__is_worker_invited_on_date %}
Boolean indicating if the contract was invited to Deel via email on a given date
{% enddocs %}

{% docs int_contract_milestone_dates__is_sign_up_completed_on_date %}
Boolean indicating if the contract completed the sign-up onboarding step on a given date.
{% enddocs %}

{% docs int_contract_milestone_dates__is_additional_docs_completed_on_date %}
Boolean indicating if the contract completed the Additional Docs Submission onboarding step on a given date.
{% enddocs %}

{% docs int_contract_milestone_dates__is_compliance_docs_completed_on_date %}
Boolean indicating if the contract contract completed the Compliance Docs Submission onboarding step on a given date.
{% enddocs %}

{% docs int_contract_milestone_dates__is_bank_details_completed_on_date %}
Boolean indicating if the contract contract completed the Bank Details Submission onboarding step on a given date.
{% enddocs %}
