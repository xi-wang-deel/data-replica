# all_contracts_activity

{% docs all_contracts_activity__unique_key %}
Primary key
{% enddocs %}

{% docs all_contracts_activity__date %}
Any day from 2018 until current date
{% enddocs %}

{% docs all_contracts_activity__is_month_last_day_or_now %}
Whether the date is the last day of the given month or the current date
{% enddocs %}

{% docs all_contracts_activity__contract_id %}
ID of the contract
{% enddocs %}

{% docs all_contracts_activity__contract_type_group %}
Sub contract type:
1. IC
    a. Pay as you go: pay_as_you_go_time_based, payg_tasks
    b. Fixed-term contract: ongoing_time_based
    c. Milestone: payg_milestones
2. EOR: eor
3. Direct Employee
    a. GP: global_payroll
    b. HRIS: hris_direct_employee
{% enddocs %}

{% docs all_contracts_activity__contract_type_main %}
Main contract type:
1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
2. EOR
3. GP
4. HRIS
{% enddocs %}
