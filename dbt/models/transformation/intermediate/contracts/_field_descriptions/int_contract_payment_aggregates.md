






# int_contract_payment_aggregates

{% docs int_contract_payment_aggregates__contract_id %}
References public.contract.id
{% enddocs %}

{% docs int_contract_payment_aggregates__contract_oid %}
Public id for contracts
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

{% docs int_contract_payment_aggregates__latest_hourly_report_status %}
Status of the last hourly report. Only for EOR and IC contracts
{% enddocs %}

{% docs int_contract_payment_aggregates__latest_hourly_report_type %}
Type of the last hourly report. Only for EOR and IC contracts. It describes what the report is about, eg work, expense, fee, etc... 
{% enddocs %}

{% docs int_contract_payment_aggregates__new_or_renewal_payment %}
Status of the last hourly report. Only for EOR and IC contracts
{% enddocs %}

{% docs int_contract_payment_aggregates__paid_work_last_complete_month_amount_usd %}
Amount in USD paid in the last completed month to the worker
{% enddocs %}

{% docs int_contract_payment_aggregates__payment_cycle_status %}
Status of the last payment cycle. Only for EOR and IC contracts
{% enddocs %}

{% docs int_contract_payment_aggregates__first_payment_at %}
Date of the first invoice payment to the contract
{% enddocs %}

{% docs int_contract_payment_aggregates__last_payment_at %}
Date of the last invoice payment to the contract
{% enddocs %}

{% docs int_contract_payment_aggregates__latest_hourly_report_reported_at %}
Report date of the last hourly report. Only for EOR and IC contracts
{% enddocs %}

{% docs int_contract_payment_aggregates__next_payment_due_at %}
Next payment date for workers. It is an expected date and will not necessarily be the actual date of payment
{% enddocs %}
