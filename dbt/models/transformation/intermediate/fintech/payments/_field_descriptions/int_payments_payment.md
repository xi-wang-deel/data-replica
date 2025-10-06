# int_payments_payment

{% docs int_payments_payment__transaction_id %}
References the transaction.id and withdrawal.internal_tx_id from public schema.
{% enddocs %}

{% docs int_payments_payment__is_successful_retry %}
Flags if a payment is a successful retry within a payment request -> this means status of the payment is SUCCESSFUL, while the status of the previoys payment was RETRIED
{% enddocs %}

{% docs int_payments_payment__previous_payment_method_uuid %}
UUID of the previous payment within the same payment request
{% enddocs %}

{% docs int_payments_payment__has_retry_new_method %}
Flags if the payment retry, within the same payment request, has a new payment method (different method uuid)
{% enddocs %}

{% docs int_payments_payment__previous_payment_status %}
Status of the previous payment within the same payment id
{% enddocs %}

{% docs int_payments_payment__is_successful_retry_new_bank_details %}
Flags if the retry, within the same payment request, is successful. We consider the bank details to be new if the method used for the successful retry is different to the previous retried payment
{% enddocs %}
