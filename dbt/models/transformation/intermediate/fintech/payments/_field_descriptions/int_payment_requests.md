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
Business logic to indicate whether or not the payment was paid via api. Here we check if the manual provider is null, or if there is a debit confirmation where the treasury id is null.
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

{% docs int_payment_requests__last_automation_result_reason %}
The reason provided for the outcome (e.g., success, failure, skip) of the last payment automation attempt.
{% enddocs %}

{% docs int_payment_requests__first_automation_result_reason %}
The reason provided for the outcome (e.g., success, failure, skip) of the first payment automation attempt.
{% enddocs %}

{% docs int_payment_requests__first_automation_result_error_code %}
The specific error code returned from the first payment automation attempt, if it failed.
{% enddocs %}

{% docs int_payment_requests__first_automation_result_message %}
The descriptive message returned from the first payment automation attempt.
{% enddocs %}

{% docs int_payment_requests__first_automation_status %}
The status (e.g., SUCCESS, FAILED) of the first payment automation attempt.
{% enddocs %}

{% docs int_payment_requests__request_completed_at %}
The timestamp when the payment request was fully completed and closed.
{% enddocs %}

{% docs int_payment_requests__invoice_id %}
The unique identifier for the invoice this payment request is associated with.
{% enddocs %}

{% docs int_payment_requests__first_automation_result_name %}
The name of the automation process or rule that was first executed for this payment request.
{% enddocs %}

{% docs int_payment_requests__invoice_due_date %}
The date when the payment for the associated invoice is due.
{% enddocs %}

{% docs int_payment_requests__first_execution_date %}
The date of the first execution attempt for the payment automation.
{% enddocs %}

{% docs int_payment_requests__first_automation_result %}
The overall result of the first payment automation attempt.
{% enddocs %}

{% docs int_payment_requests__last_automation_result_message %}
The descriptive message returned from the last payment automation attempt.
{% enddocs %}

{% docs int_payment_requests__last_automation_status %}
The status (e.g., SUCCESS, FAILED) of the last payment automation attempt.
{% enddocs %}

{% docs int_payment_requests__last_automation_result %}
The overall result of the last payment automation attempt.
{% enddocs %}

{% docs int_payment_requests__last_automation_result_error_code %}
The specific error code returned from the last payment automation attempt, if it failed.
{% enddocs %}

{% docs int_payment_requests__payout_package_name %}
The name of the payout package or batch this payment is included in.
{% enddocs %}

{% docs int_payment_requests__method_client_ref %}
The client's internal reference code for the payment method used.
{% enddocs %}

{% docs int_payment_requests__last_automation_result_name %}
The name of the automation process or rule that was last executed for this payment request.
{% enddocs %}

{% docs int_payment_requests__last_execution_date %}
The date of the last execution attempt for the payment automation.
{% enddocs %}

{% docs int_payment_requests__provider %}
The payment provider or gateway used for the transaction (e.g., Stripe, Adyen).
{% enddocs %}