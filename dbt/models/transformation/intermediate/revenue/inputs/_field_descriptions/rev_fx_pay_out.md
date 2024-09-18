# rev_fx_pay_out.md


{% docs rev_fx_pay_out__unique_key %}
Surrogate key used as unique key made by transaction_id, invoice_id, contract_id and revenue_stream_id
{% enddocs %}

{% docs rev_fx_pay_out__line_item_id %}
Always null once this revenue stream use the invoice itself as a source and not the invoice line item
{% enddocs %}

{% docs rev_fx_pay_out__transaction_id %}
Transaction identifier coming from the transaction linked to the invoice 
{% enddocs %}

{% docs rev_fx_pay_out__invoice_id %}
Identifier of the invoice that is linked to the transaction that is the source of this revenue 
{% enddocs %}

{% docs rev_fx_pay_out__contract_id %}
Contract ID that is source of this revenue stream. Important to mention that 
we don't have the contract ID on the source at transactional level, so we check if the
profile_id had a contract active in the moment that this invoice is generate and then
attribute this revenue to this contract/organization. 
If there is more than one contract active at the moment this revenue was generated, the revenue
will be split equally by those contracts
{% enddocs %}

{% docs rev_fx_pay_out__organization_id %}
Organization ID linked to the contract id attributed to this revenue
{% enddocs %}

{% docs rev_fx_pay_out__revenue_stream_id %}
Identifier of a revenue stream 
{% enddocs %}

{% docs rev_fx_pay_out__currency %}
Currency from the invoice
{% enddocs %}

{% docs rev_fx_pay_out__line_item_type %}
Always null once this revenue stream use the invoice itself as a source and not the invoice line item
{% enddocs %}

{% docs rev_fx_pay_out__invoice_status %}
Will always be null once the source of this stream is transactions
{% enddocs %}

{% docs rev_fx_pay_out__payment_method %}
Payment method from the withdrawal
{% enddocs %}

{% docs rev_fx_pay_out__fx_rate %}
FX Rate from the transaction 
{% enddocs %}

{% docs rev_fx_pay_out__amount_in_local_currency %}
Amount of revenue in the local currency. Will be split by contracts if there is more than one contract
associated to this revenue
{% enddocs %}

{% docs rev_fx_pay_out__revenue_in_usd %}
Amount of revenue in USD. Will be split by contracts if there is more than one contract
associated to this revenue
{% enddocs %}

{% docs rev_fx_pay_out__revenue_date %}
Payment date of the invoice that produces this revenue 
{% enddocs %}

{% docs rev_fx_pay_out__sales_revenue_date %}
Payment date of the invoice that produces this revenue
{% enddocs %}
