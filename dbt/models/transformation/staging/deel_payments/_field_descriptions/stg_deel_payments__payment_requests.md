 # stg_deel_payments__payment_requests

{% docs stg_deel_payments__payment_requests__beneficiary_id %}
id of payment request beneficiary, references payments.beneficiaries.id
{% enddocs %}

{% docs stg_deel_payments__payment_requests__method_uuid %}
instruction to send amount to specific method, references payments.“Method”.uuid
{% enddocs %}

{% docs stg_deel_payments__payment_requests__payment_package_id %}
id of payment package, references payments.payment_packages.id
{% enddocs %}

{% docs stg_deel_payments__payment_requests__payment_request_id %}
sequential internal id
{% enddocs %}

{% docs stg_deel_payments__payment_requests__amount %}
amount of payment request
{% enddocs %}

{% docs stg_deel_payments__payment_requests__client_ref %}
external id, serves as idempotency key
{% enddocs %}

{% docs stg_deel_payments__payment_requests__currency %}
currency of payment request
{% enddocs %}

{% docs stg_deel_payments__payment_requests__data %}
SENSITIVE json object with payment details
{% enddocs %}

{% docs stg_deel_payments__payment_requests__method_client_ref %}
instruction to split amount between all eligible methods connected to method client ref, references payments.“Method”.client_ref
{% enddocs %}

{% docs stg_deel_payments__payment_requests__payer %}
information on debtor of payment request
{% enddocs %}

{% docs stg_deel_payments__payment_requests__payout_type %}
payout type of payment request
{% enddocs %}

{% docs stg_deel_payments__payment_requests__source_country %}
country from which money is sent, references common.countries.code
{% enddocs %}

{% docs stg_deel_payments__payment_requests__status %}
status of payment request
{% enddocs %}

{% docs stg_deel_payments__payment_requests__created_at %}
created at date of payment request
{% enddocs %}

{% docs stg_deel_payments__payment_requests__due_date %}
date when money should be received
{% enddocs %}

{% docs stg_deel_payments__payment_requests__updated_at %}
record updated timestamp
{% enddocs %}

{% docs stg_deel_payments__payment_requests__aggregated_to %}
id of payment request that is used for aggregating this payment request with others
{% enddocs %}

{% docs stg_deel_payments__payment_requests__is_aggregated %}
defines if this payment request is aggregated from other payments
{% enddocs %}

{% docs stg_deel_payments__payment_requests__deleted_at %}
record deleted_at timestamp
{% enddocs %}

{% docs stg_deel_payments__payment_requests__purpose_code %}
record deleted_at timestamp
{% enddocs %}

{% docs stg_deel_payments__payment_requests__payment_reference %}
payment reference extracted from data json
{% enddocs %}

{% docs stg_deel_payments__payment_requests__is_payroll_offcycle %}
is payout_type ilike 'offcycle'
{% enddocs %}

{% docs stg_deel_payments__payment_requests__client_legal_entity_id %}
client legal entity id extracted from data json
{% enddocs %}

{% docs stg_deel_payments__payment_requests__last_credit_control_check %}
CC API response to check status of the payment package
{% enddocs %}

{% docs stg_deel_payments__payment_requests__last_credit_control_criteria_check %}
JSON holding all data related to the CC status
{% enddocs %}

{% docs stg_deel_payments__payment_requests__is_payment_request_blocked %}
Flags if the request is blocked based on the response from API
{% enddocs %}

{% docs stg_deel_payments__payment_requests__cc_status %}
Text field showing status for a package based on CC: Approved, Blocked, Skipped
{% enddocs %}