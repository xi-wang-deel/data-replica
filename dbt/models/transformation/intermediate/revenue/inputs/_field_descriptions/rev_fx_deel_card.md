# rev_fx_deel_card

{% docs rev_fx_deel_card__unique_key %}
Surrogate key used as unique key made by transaction_id, invoice_id and contract_id
{% enddocs %}

{% docs rev_fx_deel_card__line_item_id %}
Always null once this revenue stream use the invoice itself as a source and not the invoice line item
{% enddocs %}

{% docs rev_fx_deel_card__transaction_id %}
Transaction identifier coming from deel card transactions table
{% enddocs %}

{% docs rev_fx_deel_card__invoice_id %}
Null once deel card transactions are not linked to deel invoices. Those are transactions generated from Deel cards
{% enddocs %}

{% docs rev_fx_deel_card__contract_id %}
Contract ID active under the profile id in the day this transaction was generated
{% enddocs %}

{% docs rev_fx_deel_card__organization_id %}
Organization ID active under the profile id in the day this transaction was generated
{% enddocs %}

{% docs rev_fx_deel_card__revenue_stream_id %}
Identifier of a revenue stream 
{% enddocs %}

{% docs rev_fx_deel_card__currency %}
Currency from the transaction linked to the deel card transaction
{% enddocs %}

{% docs rev_fx_deel_card__line_item_type %}
Always null once this revenue stream use the invoice itself as a source and not the invoice line item
{% enddocs %}

{% docs rev_fx_deel_card__invoice_status %}
Null once deel card transactions are not linked to deel invoices. Those are transactions generated from Deel cards
{% enddocs %}

{% docs rev_fx_deel_card__payment_method %}
Null once deel card transactions are not linked to deel invoices. Those are transactions generated from Deel cards
{% enddocs %}

{% docs rev_fx_deel_card__fx_rate %}
FX rate generated dividing the amount usd and amount in local currency.
{% enddocs %}

{% docs rev_fx_deel_card__amount_in_local_currency %}
Amount coming from the transaction multiplied by the rate associated to the provider in local currency
{% enddocs %}

{% docs rev_fx_deel_card__revenue_in_usd %}
Amount coming from the transaction multiplied by the rate associated to the provider in USD
{% enddocs %}

{% docs rev_fx_deel_card__revenue_date %}
Created date of this transaction
{% enddocs %}

{% docs rev_fx_deel_card__sales_revenue_date %}
Created date of this transaction
{% enddocs %}
