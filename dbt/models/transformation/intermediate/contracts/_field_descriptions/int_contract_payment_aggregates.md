# int_contract_payment_aggregates

{% docs int_contract_payment_aggregates__contract_id %}
References public.contract.id
{% enddocs %}

{% docs int_contract_payment_aggregates__contract_oid %}
Contract public ID
{% enddocs %}

{% docs int_contract_payment_aggregates__payment_cycle_id %}
References public.payment_cycle.id
{% enddocs %}

{% docs int_contract_payment_aggregates__payroll_event_id %}
References employment.payroll_event.id
{% enddocs %}

{% docs int_contract_payment_aggregates__contract_type %}
Type of contract (payg tasks, time based, etc.)
{% enddocs %}

{% docs int_contract_payment_aggregates__contract_type_main %}
Main contract type:
1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
2. EOR
3. GP
4. HRIS
5. PEO
6. CMOD
{% enddocs %}

{% docs int_contract_payment_aggregates__is_parent_invoice %}
Whether or not the invoice is considered a parent invoice. 
A parent invoice is an invoice whose contract ID is -223 or -200 (Engineering's definition) or -218 (refund statement, we add this contract id for analytics purposes).
GP and PEO worker contracts don't have invoices therefore the field will by null for these contracts.
There are records with null for IC and EOR cycles that don't have an invoice (not paid cycles)
{% enddocs %}

{% docs int_contract_payment_aggregates__latest_hourly_report_status %}
Last hourly report status. This field is only filled for EOR and IC worker contracts
{% enddocs %}

{% docs int_contract_payment_aggregates__latest_hourly_report_type %}
Last hourly report type. This field is only filled for EOR and IC worker contracts
{% enddocs %}

{% docs int_contract_payment_aggregates__new_or_renewal_payment %}
The values could be:
1. new: for the cycles with the first payment/payroll cycle for each worker contract
2. renewal: for the cycles that is not the first payment/payroll cycle for each worker contract
3. not paid: identify the cycles that were not paid
{% enddocs %}

{% docs int_contract_payment_aggregates__paid_work_last_complete_month_amount_usd %}
Total amount, in USD, paid in the last completed month for each contract. Last completed month will be the month before the month for the current date
{% enddocs %}

{% docs int_contract_payment_aggregates__payment_cycle_status %}
The status of payment cycle for EOR and IC contracts and the status of payment request for GP worker contracts
{% enddocs %}

{% docs int_contract_payment_aggregates__unique_key %}
Unique key, by combining contract id, payroll event id and payment cycle id
{% enddocs %}

{% docs int_contract_payment_aggregates__cycle_end_date %}
Payroll cycle end date for GP worker contracts and payment cycle end date for IC and EOR contracts
{% enddocs %}

{% docs int_contract_payment_aggregates__cycle_start_date %}
Payroll cycle start date for GP worker contracts and payment cycle start date for IC and EOR contracts
{% enddocs %}

{% docs int_contract_payment_aggregates__first_payment_at %}
Date for the first payment for each contract. It is the first invoice payment date for IC and EOR contracts
and first payment request date for GP worker contracts
{% enddocs %}

{% docs int_contract_payment_aggregates__last_payment_at %}
Date for the last payment for each contract. It is the first invoice payment date for IC and EOR contracts
and last payment request date for GP worker contracts
{% enddocs %}

{% docs int_contract_payment_aggregates__latest_hourly_report_reported_at %}
Last report date for hourly reports. This field is only filled for EOR and IC worker contracts
{% enddocs %}

{% docs int_contract_payment_aggregates__next_payment_due_at %}
It is the expected pay date for the next cycle for GP worker contracts and the due date for the next payment cycle for EOR and IC contracts
{% enddocs %}

{% docs int_contract_payment_aggregates__paid_at %}
Timestamp of when the employee was paid for each cycle
{% enddocs %}

{% docs int_contract_payment_aggregates__is_offcycle %}
TRUE when the payment cycle (EOR and IC) or payroll event cycle (PEO and GP) is an offcycle
{% enddocs %}
