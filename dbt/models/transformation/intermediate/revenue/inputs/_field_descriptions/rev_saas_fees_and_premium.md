# rev_saas_fees_and_premium

{% docs rev_saas_fees_and_premium__unique_key %}
Surrogate key used as unique key made by transaction_id, invoice_id and contract_id
{% enddocs %}

{% docs rev_saas_fees_and_premium__line_item_id %}
Always null once this revenue stream use the invoice itself as a source and not the invoice line item
{% enddocs %}

{% docs rev_saas_fees_and_premium__transaction_id %}
Transaction identifier coming from the child invoice where this fee was charged
{% enddocs %}

{% docs rev_saas_fees_and_premium__invoice_id %}
Identifier of the child invoice that is the source of this revenue
{% enddocs %}

{% docs rev_saas_fees_and_premium__contract_id %}
Contract ID extracted from the description of the invoice where this fee was generated
{% enddocs %}

{% docs rev_saas_fees_and_premium__organization_id %}
Organization ID linked to the invoice 
{% enddocs %}

{% docs rev_saas_fees_and_premium__revenue_stream_id %}
Identifier of a revenue stream 
{% enddocs %}

{% docs rev_saas_fees_and_premium__currency %}
Currency from the invoice linked to this revenue 
{% enddocs %}

{% docs rev_saas_fees_and_premium__line_item_type %}
Always null once this revenue stream use the invoice itself as a source and not the invoice line item
{% enddocs %}

{% docs rev_saas_fees_and_premium__invoice_status %}
Status of the invoice source of this revenue. It can be paid or processing 
{% enddocs %}

{% docs rev_saas_fees_and_premium__payment_method %}
Payment method of the invoice
{% enddocs %}

{% docs rev_saas_fees_and_premium__fx_rate %}
FX Rate used to convert the original amount to USD
{% enddocs %}

{% docs rev_saas_fees_and_premium__amount_in_local_currency %}
Amount in the original currency coming from the invoice that is the source of this revenue
{% enddocs %}

{% docs rev_saas_fees_and_premium__revenue_in_usd %}
Amount in USD coming from the invoice that is the source of this revenue
{% enddocs %}

{% docs rev_saas_fees_and_premium__revenue_date %}
Issue date of the invoice 
{% enddocs %}

{% docs rev_saas_fees_and_premium__sales_revenue_date %}
Paid date of the invoice 
{% enddocs %}
