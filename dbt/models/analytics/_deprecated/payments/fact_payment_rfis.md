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
