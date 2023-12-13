# payments_method

{% docs payments_method__active_methods_count %}
The number of distinct payment_method_chain_id per profile_id where is_active_version = true and archived_at is null.
{% enddocs %}

{% docs payments_method__is_auto_withdraw_enabled %}
When true - we will automatically send money to this user when he is getting paid by a client, so he does not need to explicitly withdraw his funds
{% enddocs %}

{% docs payments_method__has_more_than_one_active_method %}
True if the number of active methods per profile > 1.
{% enddocs %}

# invoice_event_log

{% docs invoice_event_log__unique_key %}
Surrogate primary key
{% enddocs %}

{% docs invoice_event_log__invoice_id %}
Invoice id corresponding to the event. References public.invoice.id
{% enddocs %}

{% docs invoice_event_log__hourly_report_id %}
Hourly report id (invoice line item id) corresponding to the event. References public.hourly_report.id
{% enddocs %}

{% docs invoice_event_log__contract_id %}
Contract id attached to the invoice for the corresponding event. References public.contract.id
{% enddocs %}

{% docs invoice_event_log__contractor_profile_id %}
Contractor profile id attached to the invoice for the corresponding event. References public.profile.id for contractor type
{% enddocs %}

{% docs invoice_event_log__invoice_status %}
Status of the invoice
{% enddocs %}

{% docs invoice_event_log__line_item_status %}
Status of the invoice line item
{% enddocs %}

{% docs invoice_event_log__event_type %}
Type of event corresponding to the change: invoice or line_item
{% enddocs %}

{% docs invoice_event_log__modification_type %}
Column name corresponding to the change
{% enddocs %}

{% docs invoice_event_log__old_value %}
The previous value that was changed, for the modification_type column
{% enddocs %}

{% docs invoice_event_log__new_value %}
Value that the modification_type column was changed to
{% enddocs %}

{% docs invoice_event_log__snapshot_at %}
Timestamp of the snapshot that the change occurred at
{% enddocs %}


# withdrawal_notifications

{% docs withdrawal_notifications__is_linked_to_payment %}
Whether or not withdrawal notification is actually linked to a payment
{% enddocs %}

{% docs withdrawal_notifications__linked_payment_created_at %}
Timestamp when the linked payment was created
{% enddocs %}
