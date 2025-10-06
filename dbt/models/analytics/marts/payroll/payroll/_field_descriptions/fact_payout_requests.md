# fact_payout_requests

{% docs fact_payout_requests__contract_oid %}
Contract OID
{% enddocs %}

{% docs fact_payout_requests__employee_id %}
Employee identification
{% enddocs %}

{% docs fact_payout_requests__payout_package_id %}
Reference to payout model
{% enddocs %}

{% docs fact_payout_requests__payout_request_id %}
Table PK
{% enddocs %}

{% docs fact_payout_requests__payroll_event_id %}
ID of payroll cycle
{% enddocs %}

{% docs fact_payout_requests__third_party_id %}
Third party table reference
{% enddocs %}

{% docs fact_payout_requests__amount %}
Amount paid in local currency
{% enddocs %}

{% docs fact_payout_requests__bank_reference %}
First bank reference
{% enddocs %}

{% docs fact_payout_requests__informational_status %}
Define if the request is paid by client or by deel, for filter by CFMs
{% enddocs %}

{% docs fact_payout_requests__last_payout_request_status %}
The last status for the payout request
{% enddocs %}

{% docs fact_payout_requests__payout_request_payment_timeliness %}
'on_time' - when last payment date is the due date
'late' - when the last payment is after the due date
'early' - when the last payment is before the due date
'due_today' - there is no payment date and the due date is today
'overdue' - there is no payment date and the due date is overdue
'due_later' - there is no payment date and the due date is in the future
'missing_due_date_and_not_paid' - there is no payment date and no due date
'missing_due_date_and_paid' - there is a payment date, but no due date
{% enddocs %}

{% docs fact_payout_requests__third_party_default_payer %}
Payer type for liabilities payout packages
{% enddocs %}

{% docs fact_payout_requests__first_request_approved_at %}
First date when the payout request was approved
{% enddocs %}

{% docs fact_payout_requests__first_request_created_at %}
First date when the payout request was created
{% enddocs %}

{% docs fact_payout_requests__first_request_payment_done_at %}
First date when the payout request was concluded
{% enddocs %}

{% docs fact_payout_requests__last_request_approved_at %}
Last date when the payout request was approved
{% enddocs %}

{% docs fact_payout_requests__last_request_created_at %}
Last date when the payout request was created. The same payout request can be create multiples times by manual processes
{% enddocs %}

{% docs fact_payout_requests__last_request_payment_done_at %}
Last date when the payout request was considered concluded.
{% enddocs %}

{% docs fact_payout_requests__payout_request_deleted_at %}
Date when the payout request was deleted
{% enddocs %}

{% docs fact_payout_requests__payout_request_due_date %}
Expected date to pay the payout request
{% enddocs %}
