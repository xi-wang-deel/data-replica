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


# base_deel_payments__payment_transactions

{% docs base_deel_payments__payment_transactions__amount %}
Transaction amount, multiplied by -1
{% enddocs %}

{% docs base_deel_payments__payment_transactions__fixerio_rate %}
Conversion rate for transaction currency to USD (divide)
{% enddocs %}

{% docs base_deel_payments__payment_transactions__hours_to_first_status_change_by_agent %}
Number of hours from created to first status change by agent
{% enddocs %}

{% docs base_deel_payments__payment_transactions__hours_to_completed_by_agent %}
Number of hours from created to completed by agent
{% enddocs %}

{% docs base_deel_payments__payment_transactions__is_first_status_change_duration_sla_breached %}
Whether or not the time to first status change by agent breaches SLA
{% enddocs %}

{% docs base_deel_payments__payment_transactions__is_completed_duration_sla_breached %}
Whether or not the time to completed by agent breaches SLA
{% enddocs %}

{% docs base_deel_payments__payment_transactions__first_status_change_by_agent_timestamp %}
Timestamp of first status change by agent
{% enddocs %}

{% docs base_deel_payments__payment_transactions__status_changed_by_agent_to_completed_timestamp %}
Timestamp when status changed to completed by agent
{% enddocs %}

{% docs base_deel_payments__payment_transactions__status_changed_by_agent_to_in_progress_timestamp %}
Timestamp when status changed to in progress by agent
{% enddocs %}

{% docs base_deel_payments__payment_transactions__status_changed_by_agent_to_skipped_timestamp %}
Timestamp when status changed to skipped by agent
{% enddocs %}

{% docs base_deel_payments__payment_transactions__status_changed_by_agent_to_pending_timestamp %}
Timestamp when status changed to pending by agent
{% enddocs %}
