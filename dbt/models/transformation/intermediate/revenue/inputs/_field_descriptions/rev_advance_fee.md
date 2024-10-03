# rev_advance_fee

{% docs rev_advance_fee__unique_key %}
Surrogate key used as unique key made by transaction_id and contract_id
{% enddocs %}

{% docs rev_advance_fee__line_item_id %}
Always null once this revenue stream use the invoice itself as a source and not the invoice line item
{% enddocs %}

{% docs rev_advance_fee__transaction_id %}
Transaction identifier coming from the payment statement/child invoices 
{% enddocs %}

{% docs rev_advance_fee__invoice_id %}
Identifier of the payment statement/parent invoice that is the source of this revenue
{% enddocs %}

{% docs rev_advance_fee__contract_id %}
Contract ID coming from the advances table
{% enddocs %}

{% docs rev_advance_fee__organization_id %}
Organization ID linked to the contract id 
{% enddocs %}

{% docs rev_advance_fee__revenue_stream_id %}
Identifier of a revenue stream 
{% enddocs %}

{% docs rev_advance_fee__currency %}
Currency from the transaction linked to the invoice of this revenue 
{% enddocs %}

{% docs rev_advance_fee__line_item_type %}
Always null once this revenue stream use the invoice itself as a source and not the invoice line item
{% enddocs %}

{% docs rev_advance_fee__invoice_status %}
Null once invoices is not a source of this stream
{% enddocs %}

{% docs rev_advance_fee__payment_method %}
Payment method of the transaction
{% enddocs %}

{% docs rev_advance_fee__fx_rate %}
The charge always will be in USD
{% enddocs %}

{% docs rev_advance_fee__amount_in_local_currency %}
Amount in the original currency coming from the transaction that is the source of this revenue
{% enddocs %}

{% docs rev_advance_fee__revenue_in_usd %}
Amount coming from the transaction that is the source of this revenue converted to USD
{% enddocs %}

{% docs rev_advance_fee__revenue_date %}
Created date of the transaction source of this revenue
{% enddocs %}

{% docs rev_advance_fee__sales_revenue_date %}
Created date of the transaction source of this revenue
{% enddocs %}
