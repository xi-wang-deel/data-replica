# rev_background_checks

{% docs rev_background_checks__unique_key %}
Surrogate key used as unique key made by transaction_id, invoice_id and contract_id
{% enddocs %}

{% docs rev_background_checks__line_item_id %}
Always null once this revenue stream use the invoice itself as a source and not the invoice line item
{% enddocs %}

{% docs rev_background_checks__transaction_id %}
Transaction identifier coming from the payment statement/child invoices 
{% enddocs %}

{% docs rev_background_checks__invoice_id %}
Identifier of the payment statement/parent invoice that is the source of this revenue
{% enddocs %}

{% docs rev_background_checks__contract_id %}
Contract ID that is source of this revenue stream. Here the invoice originally will come 
under negative contract id but we use the contract oid from the description of the invoice, 
connect with the contracts table to get the contract id and attribute to this revenue
{% enddocs %}

{% docs rev_background_checks__organization_id %}
Organization ID that comes from the invoice
{% enddocs %}

{% docs rev_background_checks__revenue_stream_id %}
Identifier of a revenue stream 
{% enddocs %}

{% docs rev_background_checks__currency %}
Currency from the transaction linked to the invoice of this revenue 
{% enddocs %}

{% docs rev_background_checks__line_item_type %}
Always null once this revenue stream use the invoice itself as a source and not the invoice line item
{% enddocs %}

{% docs rev_background_checks__invoice_status %}
Invoice status from the payment statement/parent invoice id. We recognize 
this revenue stream by the status processing, paid and refunded 
{% enddocs %}

{% docs rev_background_checks__payment_method %}
Payment method from the invoice linked to this revenue
{% enddocs %}

{% docs rev_background_checks__fx_rate %}
FX Rate from the invoice id. If we don't have the fx rate 
coming from the invoice, we get it from Forex
{% enddocs %}

{% docs rev_background_checks__amount_in_local_currency %}
Amount in the original currency coming from the transaction that is the source of this revenue
{% enddocs %}

{% docs rev_background_checks__revenue_in_usd %}
Amount coming from the transaction that is the source of this revenue converted to USD
{% enddocs %}

{% docs rev_background_checks__revenue_date %}
Payment date of the invoice that produces this revenue 
{% enddocs %}

{% docs rev_background_checks__sales_revenue_date %}
Payment date of the invoice that produces this revenue
{% enddocs %}
