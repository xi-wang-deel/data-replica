# int_payment_requests

{% docs int_payment_requests__amount_usd %}
amount in USD
{% enddocs %}

{% docs int_payment_requests__number_of_retries %}
Number of payment request retries
{% enddocs %}

{% docs int_payment_requests__is_payment_retried %}
Whether or not the payment request has been retried at least once
{% enddocs %}

{% docs int_payment_requests__is_payment_executed_via_api %}
Business logic to indicate whether or not the payment was paid via api. Here we check if the manual provider is null
{% enddocs %}

{% docs int_payment_requests__request_first_retried_at %}
Timestamp when the request was first retried
{% enddocs %}

{% docs int_payment_requests__request_last_retried_at %}
Timestamp when the request was last retried
{% enddocs %}

{% docs int_payment_requests__payroll_event_id %}
ID of payroll event (cycle). FK for payroll models in deel_employment schema
{% enddocs %}

{% docs int_payment_requests__treasury_id %}
ID of treasury transaction from debit_confirmation_data JSON
{% enddocs %}

{% docs int_payment_requests__assignee_per_country_user_id %}
Most recent assignee user id for a given employment_country derived from assignment_rules
{% enddocs %}

{% docs int_payment_requests__debit_confirmed_at %}
Timestamp when the debit was confirmed from debit_confirmation_data JSON
{% enddocs %}

{% docs int_payment_requests__is_earned_wage_access %}
True if the payment request comes from an Earned Wage Access withdrawal
{% enddocs %}

{% docs int_payment_requests__product %}
payout_type in ('EOR_LIABILITIES', 'EOR_BENEFITS', 'GP_BENEFITS', 'GP_LIABILITIES', 'CORPORATE_LIABILITIES') then 'THIRD_PARTY_V1'
when payout_type in ('FUNDING', 'VENDOR') from payment requests stg
{% enddocs %}

{% docs int_payment_requests__is_debit_confirmed %}
when debit confirmations data has the payment_id then it is confirmed
{% enddocs %}

{% docs int_payment_requests__is_automation_triggered %}
when automation data has the payment_id then it is triggered
{% enddocs %}

{% docs int_payment_requests__assignee_id %}
assignee_id that is added from assignments table
{% enddocs %}

{% docs int_payment_requests__checks_passed %}
Array containing the list of checks passed when checking the credit control status
{% enddocs %}

{% docs int_payment_requests__checks_failed %}
Array containing the list of checks failed when checking the credit control status
{% enddocs %}