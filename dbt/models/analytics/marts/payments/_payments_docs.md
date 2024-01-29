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


# fact_payment_rfis

{% docs fact_payment_rfis__rfi_id %}
Primary key
{% enddocs %}

{% docs fact_payment_rfis__psp %}
PAyment service provider (psp): 'wise', 'jpmorgan', or 'dlocal'
{% enddocs %}

{% docs fact_payment_rfis__type %}
'rfi' or 'failed'
{% enddocs %}

{% docs fact_payment_rfis__link %}
Link to RFI email
{% enddocs %}

{% docs fact_payment_rfis__deel_invoice_id %}
Link to Deel invoice table
{% enddocs %}

{% docs fact_payment_rfis__deel_withdrawal_id %}
Link to Deel withdrawal table
{% enddocs %}

{% docs fact_payment_rfis__deel_responed %}
Date of Deel RFI response
{% enddocs %}

{% docs fact_payment_rfis__psp_last_status %}
psp last status: 'test' or null
{% enddocs %}

{% docs fact_payment_rfis__rfi_created_at %}
Timestamp when the rfi was created
{% enddocs %}

{% docs fact_payment_rfis__rfi_subject %}
RFI email subject line
{% enddocs %}


# payment_classifier_automation_rate

{% docs payment_classifier_automation_rate__payment_type %}
Payment type
{% enddocs %}

{% docs payment_classifier_automation_rate__total_events %}
Number of total events
{% enddocs %}

{% docs payment_classifier_automation_rate__total_automated_events %}
Total number of automated events
{% enddocs %}

{% docs payment_classifier_automation_rate__total_manual_events %}
Total number of manual events
{% enddocs %}

{% docs payment_classifier_automation_rate__total_inaccurate_events %}
Total number of events where a payment transaction has automated and manual events
{% enddocs %}

{% docs payment_classifier_automation_rate__month %}
Month of aggregation statistics
{% enddocs %}


# fact_transactions

{% docs fact_transactions__used_psp %}
Transaction PSP if used
{% enddocs %}

{% docs fact_transactions__transaction_country %}
Transaction country
{% enddocs %}

{% docs fact_transactions__currency_fx_rate %}
Conversion rate for transaction currency to USD (divide)
{% enddocs %}

{% docs fact_transactions__amount_usd %}
Transaction amount in USD
{% enddocs %}

