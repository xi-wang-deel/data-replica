# int_payout_requests_enriched

{% docs int_payout_requests_enriched__contract_oid %}
Contract OID
{% enddocs %}

{% docs int_payout_requests_enriched__employee_id %}
Employee identification. FK for employee models
{% enddocs %}

{% docs int_payout_requests_enriched__payout_package_id %}
FK for payout model
{% enddocs %}

{% docs int_payout_requests_enriched__payout_request_id %}
Table PK
{% enddocs %}

{% docs int_payout_requests_enriched__payroll_event_id %}
ID of payroll cycle
{% enddocs %}

{% docs int_payout_requests_enriched__third_party_id %}
Third party table reference
{% enddocs %}

{% docs int_payout_requests_enriched__amount %}
Amount paid in local currency
{% enddocs %}

{% docs int_payout_requests_enriched__bank_reference %}
First bank reference
{% enddocs %}

{% docs int_payout_requests_enriched__counterparty_name %}
""
{% enddocs %}

{% docs int_payout_requests_enriched__first_request_approved_at %}
First date when the payout request was approved
{% enddocs %}

{% docs int_payout_requests_enriched__first_request_created_at %}
First date when the payout request was created
{% enddocs %}

{% docs int_payout_requests_enriched__first_request_payment_done_at %}
First date when the payout request was concluded
{% enddocs %}

{% docs int_payout_requests_enriched__last_request_approved_at %}
Last date when the payout request was approved
{% enddocs %}

{% docs int_payout_requests_enriched__last_request_created_at %}
Last date when the payout request was created. The same payout request can be create multiples times by manual processes 
{% enddocs %}

{% docs int_payout_requests_enriched__last_request_payment_done_at %}
Last date when the payout request was considered concluded.
{% enddocs %}

{% docs int_payout_requests_enriched__payout_request_payment_timeliness %}
'on_time' - when last payment date is the due date
'late' - when the last payment is after the due date
'early' - when the last payment is before the due date
'due_today' - there is no payment date and the due date is today
'overdue' - there is no payment date and the due date is overdue
'due_later' - there is no payment date and the due date is in the future
'missing_due_date_and_not_paid' - there is no payment date and no due date
'missing_due_date_and_paid' - there is a payment date, but no due date
{% enddocs %}

{% docs int_payout_requests_enriched__status %}
Payout request last status
{% enddocs %}

{% docs int_payout_requests_enriched__payout_request_deleted_at %}
Date when the payout request was deleted
{% enddocs %}

{% docs int_payout_requests_enriched__payout_request_due_date %}
Expected date to pay the payout request
{% enddocs %}

{% docs int_payout_requests_enriched__third_party_default_payer %}
Payer type for liabilities payout packages
{% enddocs %}

{% docs int_payout_requests_enriched__informational_status %}
Define if the request is paid by client or by deel, for filter by CFMs
{% enddocs %}
