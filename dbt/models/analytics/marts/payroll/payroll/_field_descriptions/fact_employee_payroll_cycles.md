# fact_employee_payroll_cycles

{% docs fact_employee_payroll_cycles__contract_oid %}
"Hashed ID for the contract, used on Deel Platform."
{% enddocs %}

{% docs fact_employee_payroll_cycles__payroll_event_id %}
"payroll event id"
{% enddocs %}

{% docs fact_employee_payroll_cycles__payroll_legal_entity_id %}
"legal entity id"
{% enddocs %}

{% docs fact_employee_payroll_cycles__contract_type_main %}
"Main contract type:
1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
2. EOR
3. GP
4. HRIS
5. PEO
6. CMOD
{% enddocs %}

{% docs fact_employee_payroll_cycles__has_payment_request_completed %}
"boolean field indicated whether the employee has their payment request completed in that payroll cycle"
{% enddocs %}

{% docs fact_employee_payroll_cycles__unique_key %}
""
{% enddocs %}

{% docs fact_employee_payroll_cycles__cycle_end_date %}
"Payroll event/cycle end date"
{% enddocs %}

{% docs fact_employee_payroll_cycles__cycle_start_date %}
"Payroll event/cycle start date"
{% enddocs %}

{% docs fact_employee_payroll_cycles__pay_cycle_due_date %}
"payroll cycle's expected date to have payment requests completed"
{% enddocs %}

{% docs fact_employee_payroll_cycles__payment_request_completed_at %}
"timestamp when the payment request was completed"
{% enddocs %}

{% docs fact_employee_payroll_cycles__payment_request_created_at %}
"timestamp when the payment request was created"
{% enddocs %}

{% docs fact_employee_payroll_cycles__first_payroll_submitted_at %}
"payroll cycle's first payroll submission timestamp"
{% enddocs %}

{% docs fact_employee_payroll_cycles__payment_request_initiated_at %}
"Timestamp to denote when the payment part was initiated by API"
{% enddocs %}

{% docs fact_employee_payroll_cycles__payment_request_execution_date %}
"The date when the payment_request_part should be executed to reach the beneficiary's bank account on time"
{% enddocs %}

{% docs fact_employee_payroll_cycles__payment_request_max_arrival_time %}
"Timestamp to specify max date when the money for this payment request is supposed to reach the beneficiary’s bank account. This is used mostly for filtering and running payroll however it’s NOT used for the actual payment process, so it is NOT guaranteed in any how that the money will actually arrive by this date"
{% enddocs %}

{% docs fact_employee_payroll_cycles__amount_recurring_items %}
sum of recurring items
{% enddocs %}

{% docs fact_employee_payroll_cycles__employment_id %}
employee id from int_deel_employment_payroll_events_joined
{% enddocs %}

{% docs fact_employee_payroll_cycles__active_employee_recurring_items %}
count of recurring item_id from stg_deel_employment__employee_recurring_items 
{% enddocs %}

{% docs fact_employee_payroll_cycles__has_employee_recurring_items %}
if active_employee_recurring_items has greater than 0 results then true, else false
{% enddocs %}