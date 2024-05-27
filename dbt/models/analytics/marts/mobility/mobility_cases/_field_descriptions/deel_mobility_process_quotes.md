

# deel_mobility_process_quotes

{% docs deel_mobility_process_quotes__is_invoice_paid %}
Boolean for the invoice being paid
{% enddocs %}

{% docs deel_mobility_process_quotes__quote_id %}
Unique ID for the record
{% enddocs %}

{% docs deel_mobility_process_quotes__invoice_amount %}
Amount invoiced for the quote
{% enddocs %}

{% docs deel_mobility_process_quotes__invoice_amount_usd %}
Amount invoiced for the quote in USD
{% enddocs %}

{% docs deel_mobility_process_quotes__is_processed %}
Boolean for has the quote been processed
{% enddocs %}

{% docs deel_mobility_process_quotes__minutes_in_awaiting_payment %}
how many minutes has the invoice spent in awaiting payment status
{% enddocs %}

{% docs deel_mobility_process_quotes__minutes_in_pending_approval %}
how many minutes has the invoice spent in pending approval status
{% enddocs %}

{% docs deel_mobility_process_quotes__minutes_in_rejected %}
how many minutes has the invoice spent in rejected status
{% enddocs %}

{% docs deel_mobility_process_quotes__minutes_to_pay %}
how many minutes it took the client to pay the invoice since creation
{% enddocs %}

{% docs deel_mobility_process_quotes__minutes_to_process %}
how many minutes it took for the quote to be processed
{% enddocs %}

{% docs deel_mobility_process_quotes__status %}
current status of the quote according to quote status table
{% enddocs %}

{% docs deel_mobility_process_quotes__created_at %}
Timestamp when the invoice record was created
{% enddocs %}

{% docs deel_mobility_process_quotes__paid_at %}
timestamp when client paid
{% enddocs %}

{% docs deel_mobility_process_quotes__processed_at %}
date when the invoice was processed, it can happen when the invoice is paid or before Deel receives the funds if it is trusted to receive the money later on. The invoice processing step means that any business logic to release the invoice goods is triggered, it usually means allowing releasing the invoice funds when the invoice is due regardless of client payment status
{% enddocs %}
