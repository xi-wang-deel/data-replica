{% docs deel_payments_withdrawal_notification__id %}
Standard auto incrementing identifier.
{% enddocs %}

{% docs deel_payments_withdrawal_notification__notification_type %}
The withdrawal notification type:
* UPDATE - Payment provider submitted a payment update, usually the status.
* RFI - Payment provider is requesting additional documents from the recipient to execute the payout.
{% enddocs %}

{% docs deel_payments_withdrawal_notification__notes %}
Deprecated column. Was never used - Notes regarding the withdrawal notification
{% enddocs %}

{% docs deel_payments_withdrawal_notification__data %}
JSON object with provider withdrawal attempt response data.
{% enddocs %}

{% docs deel_payments_withdrawal_notification__created_at %}
{% enddocs %}

{% docs deel_payments_withdrawal_notification__deleted_at %}
{% enddocs %}

{% docs deel_payments_withdrawal_notification__completed_at %}
Default field for action completed, null in this table
{% enddocs %}

{% docs deel_payments_withdrawal_notification__updated_at %}
{% enddocs %}

{% docs deel_payments_withdrawal_notification__ops_review_status %}
The status of the payment:
* PENDING - The notification is waiting for fintech ops action.
* IN_PROGRESS - The notification being investigated by fintech ops.
* COMPLETED - The notification was handled by fintech ops.
* SKIPPED - The notification was skipped by fintech ops.
{% enddocs %}

{% docs deel_payments_withdrawal_notification__provider %}
The provider in which the withdrawal was made. Examples: 'bts', 'dlocal', 'jpmorgan', 'revolut', 'wise'
{% enddocs %}

{% docs deel_payments_withdrawal_notification__payment_id %}
Integer id reference for Payments table.
{% enddocs %}

{% docs deel_payments_withdrawal_notification__external_ref %}
Before the payment is COMPLETED this column references to the external payment reference. 
After the withdrawal is COMPLETED it references the same payment_id row in Payments table.
External withdrawal reference.
{% enddocs %}

{% docs deel_payments_withdrawal_notification__is_known_error %}
True/False
{% enddocs %}

{% docs deel_payments_withdrawal_notification__rfi_type %}
used in pair with notification_type = RFI
{% enddocs %}

{% docs deel_payments_withdrawal_notification__payment_type %}
Used to specify payment type, depends on notification_type value.
{% enddocs %}

{% docs deel_payments_withdrawal_notification__payment_status %}
Updated status of the linked payment, used with status_updates
{% enddocs %}

{% docs deel_payments_withdrawal_notification__eta_label %}
ETA label extracted from list
{% enddocs %}
