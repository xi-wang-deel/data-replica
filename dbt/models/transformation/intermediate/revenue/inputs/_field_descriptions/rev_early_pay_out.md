# rev_early_pay_out

{% docs rev_early_pay_out__unique_key %}
Surrogate key used as unique key made by transaction_id, invoice_id and contract_id
{% enddocs %}

{% docs rev_early_pay_out__line_item_id %}
Always null once this revenue stream use the invoice itself as a source and not the invoice line item
{% enddocs %}

{% docs rev_early_pay_out__transaction_id %}
Transaction identifier that is the source of this stream
{% enddocs %}

{% docs rev_early_pay_out__invoice_id %}
Invoice ID linked to the transaction of the early payout
{% enddocs %}

{% docs rev_early_pay_out__contract_id %}
Contract ID active for this profile in the day this revenue was generated
{% enddocs %}

{% docs rev_early_pay_out__organization_id %}
Organization ID linked to the contract that generated this revenue 
{% enddocs %}

{% docs rev_early_pay_out__revenue_stream_id %}
Identifier of a revenue stream 
{% enddocs %}

{% docs rev_early_pay_out__currency %}
Currency from the transaction linked to the transaction of this revenue 
{% enddocs %}

{% docs rev_early_pay_out__line_item_type %}
Always null once this revenue stream use the invoice itself as a source and not the invoice line item
{% enddocs %}

{% docs rev_early_pay_out__invoice_status %}
Invoice status of the invoice linked to this transaction 
{% enddocs %}

{% docs rev_early_pay_out__payment_method %}
Payment method of the transaction
{% enddocs %}

{% docs rev_early_pay_out__fx_rate %}
FX Rate used to convert the original amount to USD
{% enddocs %}

{% docs rev_early_pay_out__amount_in_local_currency %}
Amount in the original currency coming from the transaction that is the source of this revenue
{% enddocs %}

{% docs rev_early_pay_out__revenue_in_usd %}
Amount coming from the transaction that is the source of this revenue converted to USD
{% enddocs %}

{% docs rev_early_pay_out__revenue_date %}
Created date of the transaction source of this revenue
{% enddocs %}

{% docs rev_early_pay_out__sales_revenue_date %}
Created date of the transaction source of this revenue
{% enddocs %}