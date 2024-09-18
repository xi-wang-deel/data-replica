# rev_contractual_rev.md


{% docs rev_contractual_rev__unique_key %}
Surrogate key used as unique key made by transaction_id, invoice_id 
{% enddocs %}

{% docs rev_contractual_rev__line_item_id %}
Always null once this revenue stream use the invoice itself as a source and not the invoice line item
{% enddocs %}

{% docs rev_contractual_rev__transaction_id %}
Transaction identifier coming from the transaction linked to the invoice 
{% enddocs %}

{% docs rev_contractual_rev__invoice_id %}
Identifier of the invoice that is the source of this revenue 
{% enddocs %}

{% docs rev_contractual_rev__contract_id %}
Contract ID will be always null once this revenues comes with negative contract ids
and the profiles associated to this stream are the ones from clients and not
contractors, EOR and etc 
{% enddocs %}

{% docs rev_contractual_rev__organization_id %}
Organization ID linked to the invoice attributed to this revenue
{% enddocs %}

{% docs rev_contractual_rev__revenue_stream_id %}
Identifier of a revenue stream 
{% enddocs %}

{% docs rev_contractual_rev__currency %}
Currency from the invoice
{% enddocs %}

{% docs rev_contractual_rev__line_item_type %}
Always null once this revenue stream use the invoice itself as a source and not the invoice line item
{% enddocs %}

{% docs rev_contractual_rev__invoice_status %}
Status of the revenue invoice. Will always be processing or paid
{% enddocs %}

{% docs rev_contractual_rev__payment_method %}
Payment method from the invoice
{% enddocs %}

{% docs rev_contractual_rev__fx_rate %}
FX Rate from the invoice
{% enddocs %}

{% docs rev_contractual_rev__amount_in_local_currency %}
Amount of the invoice generating this revenue in the local currency
{% enddocs %}

{% docs rev_contractual_rev__revenue_in_usd %}
Amount of the invoice generating this revenue in USD
{% enddocs %}

{% docs rev_contractual_rev__revenue_date %}
Created date of the invoice that produces this revenue 
{% enddocs %}

{% docs rev_contractual_rev__sales_revenue_date %}
Created date of the invoice that produces this revenue
{% enddocs %}
