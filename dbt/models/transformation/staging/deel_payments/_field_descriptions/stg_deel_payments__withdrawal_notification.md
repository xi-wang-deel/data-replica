# stg_deel_payments__withdrawal_notification

{% docs stg_deel_payments__withdrawal_notification__withdrawal_notification_id %}
Primary key
{% enddocs %}

{% docs stg_deel_payments__withdrawal_notification__payment_id %}
Integer id reference for Payments table.
{% enddocs %}

{% docs stg_deel_payments__withdrawal_notification__external_ref %}
Before the payment is COMPLETED this column references to the external payment reference. 
After the withdrawal is COMPLETED it references the same payment_id row in Payments table.
External withdrawal reference.
{% enddocs %}

{% docs stg_deel_payments__withdrawal_notification__provider %}
The provider in which the withdrawal was made. Examples: 'bts', 'dlocal', 'jpmorgan', 'revolut', 'wise'
{% enddocs %}

{% docs stg_deel_payments__withdrawal_notification__notification_type %}
The withdrawal notification type:
* UPDATE - Payment provider submitted a payment update, usually the status.
* RFI - Payment provider is requesting additional documents from the recipient to execute the payout.
{% enddocs %}

{% docs stg_deel_payments__withdrawal_notification__ops_review_status %}
The status of the payment:
* PENDING - The notification is waiting for fintech ops action.
* IN_PROGRESS - The notification being investigated by fintech ops.
* COMPLETED - The notification was handled by fintech ops.
* SKIPPED - The notification was skipped by fintech ops.
{% enddocs %}

{% docs stg_deel_payments__withdrawal_notification__notes %}
Deprecated column. Was never used - Notes regarding the withdrawal notification
{% enddocs %}

{% docs stg_deel_payments__withdrawal_notification__rfi_type %}
used in pair with notification_type = RFI
{% enddocs %}

{% docs stg_deel_payments__withdrawal_notification__payment_status %}
Updated status of the linked payment, used with status_updates
{% enddocs %}

{% docs stg_deel_payments__withdrawal_notification__payment_type %}
Used to specify payment type, depends on notification_type value.
{% enddocs %}

{% docs stg_deel_payments__withdrawal_notification__provider_delay_duration %}
Delay duration from the provider
{% enddocs %}

{% docs stg_deel_payments__withdrawal_notification__is_known_error %}
True/False
{% enddocs %}

{% docs stg_deel_payments__withdrawal_notification__eta_at %}
Timestamp of the ETA
{% enddocs %}

{% docs stg_deel_payments__withdrawal_notification__completed_at %}
Default field for action completed, null in this table
{% enddocs %}

{% docs stg_deel_payments__withdrawal_notification__created_at %}
Timestamp when the withdrawal notification record was created
{% enddocs %}

{% docs stg_deel_payments__withdrawal_notification__updated_at %}
Timestamp when the withdrawal notification record was last updated
{% enddocs %}

{% docs stg_deel_payments__withdrawal_notification__data %}
JSON object with provider withdrawal attempt response data.
{% enddocs %}