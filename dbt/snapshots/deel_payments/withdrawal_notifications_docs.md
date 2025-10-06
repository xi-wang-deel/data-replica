{% docs deel_payments_withdrawal_notifications__id %}
Standard auto incrementing identifier.
{% enddocs %}

{% docs deel_payments_withdrawal_notifications__payment_id %}
Foreign key. References payments.payment.id
{% enddocs %}

{% docs deel_payments_withdrawal_notifications__ops_review_status %}
The status of the payment:
* PENDING - The notification is waiting for fintech ops action.
* IN_PROGRESS - The notification being investigated by fintech ops.
* COMPLETED - The notification was handled by fintech ops.
* SKIPPED - The notification was skipped by fintech ops.
{% enddocs %}

{% docs deel_payments_withdrawal_notifications__payment_status %}
Updated status of the linked payment, used with status_updates
{% enddocs %}

{% docs deel_payments_withdrawal_notifications__created_at %}
Timestamp when the record was created
{% enddocs %}

{% docs deel_payments_withdrawal_notifications__updated_at %}
Timestamp when the record was last updated
{% enddocs %}

{% docs deel_payments_withdrawal_notifications___fivetran_deleted %}
Whether or not the record was (hard) deleted via Fivetran
{% enddocs %}
