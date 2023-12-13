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

{% docs payment_classifier_automation_rate__month %}
Month of aggregation statistics
{% enddocs %}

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
