# rev_deel_cards_interchange

{% docs rev_deel_cards_interchange__transaction_id %}
Transaction identifier coming from deel card transactions table
{% enddocs %}

{% docs rev_deel_cards_interchange__invoice_id %}
Null once deel card transactions are not linked to deel invoices. Those are transactions generated from Deel cards
{% enddocs %}

{% docs rev_deel_cards_interchange__contract_id %}
Contract ID active under the profile id in the day this transaction was generated
{% enddocs %}

{% docs rev_deel_cards_interchange__organization_id %}
Organization ID active under the profile id in the day this transaction was generated
{% enddocs %}

{% docs rev_deel_cards_interchange__currency %}
Currency from the transaction linked to the deel card transaction
{% enddocs %}

{% docs rev_deel_cards_interchange__invoice_status %}
Null once deel card transactions are not linked to deel invoices. Those are transactions generated from Deel cards
{% enddocs %}

{% docs rev_deel_cards_interchange__payment_method %}
Null once deel card transactions are not linked to deel invoices. Those are transactions generated from Deel cards
{% enddocs %}

{% docs rev_deel_cards_interchange__fx_rate %}
FX rate generated dividing the amount usd and amount in local currency.
{% enddocs %}

{% docs rev_deel_cards_interchange__amount_in_local_currency %}
Amount coming from the transaction multiplied by the rate associated to the provider in local currency
{% enddocs %}

{% docs rev_deel_cards_interchange__revenue_in_usd %}
Amount coming from the transaction multiplied by the rate associated to the provider in USD
{% enddocs %}

{% docs rev_deel_cards_interchange__revenue_date %}
Created date of this transaction
{% enddocs %}

{% docs rev_deel_cards_interchange__sales_revenue_date %}
Created date of this transaction
{% enddocs %}
