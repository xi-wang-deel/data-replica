# base_deel_payments__payment

{% docs base_deel_payments__payment__is_treasury_transfer_payment %}
Whether or not the payment is a treasury transfer payment
(`payments.method_client_type = TREASURY_V1`)
For this case, client_ref is connected to `treasury.transfers.client_ref`
{% enddocs %}

{% docs base_deel_payments__payment__is_payment_request_part_payment %}
Whether or not the payment is a payment request payment
(`payments.method_client_type = GP_V1`)
For this case, client_ref is connected to `payments_admin.payment_request_parts.request_id`
{% enddocs %}
