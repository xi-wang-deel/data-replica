# stg_deel_payments_admin__payment_request_parts

{% docs stg_deel_payments_admin__payment_request_parts__payment_request_part_id %}
Standard auto incrementing identifier
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__payment_request_id %}
ID of the related record in the `payments_admin.PaymentRequest` table
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__request_id %}
ID (cuid) of the related record in the `PaymentRequest.requestId + method_version_id`
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__external_id %}
Our internal PSP identifier, assigned when the `payment_request_part` is successfully initiated, equals to `bts.PaymentRequests.uuid`
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__method_chain_id %}
Related payment method in `payments.Method.method_chain_id` table
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__method_uuid %}
Related payment method version in `payments.Method.method_uuid` table
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__manual_psp %}
Payment provider identifier that was used to send the money for this payment request part manually in the psp portal
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__provider_ref %}
An external PSP identifier, used for manual reconciliation and investigation, optionally assigned when the `payment_request_part` is successfully initiated, equals to `bts.PaymentAttempts.provider_ref`
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__status %}
Status of the payment part
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__amount %}
Amount to be paid by this particular `payment_request_part`, calculated as `PaymentRequest.amount * payment_request_part.funds_distribution / 100`
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__funds_distribution %}
Funds distribution in percentage, represents the part of related `PaymentRequest.amount` to be paid in scope of this specific `payment_request_part`
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__retried_with %}
ID of the `payment_request_part` that was retried
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__is_manually_paid %}
Flag to denote if the payment part was manually paid
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__created_at %}
Timestamp to denote when the payment part was created
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__updated_at %}
Timestamp to denote when the payment part was updated
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__deleted_at %}
Timestamp to denote when the payment part was deleted
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__beneficiary_details %}
<b>SENSITIVE</b> JSON with all the requirements related to the beneficiary destination account that will be passed to the payment provider, the requirements can vary depending on the provider
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__debtor_details %}
<b>SENSITIVE</b> JSON with the debtor account details (Usually a deel account) where the money will be deducted, the format is defined by the payment provider
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__payment_request_payload %}
<b>SENSITIVE</b> JSON containing the details of the data used to create the payment request
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__psp_request_payload %}
<b>SENSITIVE</b> JSON with the payment request details sent to the payment provider. The content depends on the provider
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__psp_response_payload %}
<b>SENSITIVE</b> JSON with the payment provider response after the payment request was initiated
{% enddocs %}
