# rev_fx_pay_in_spread

{% docs rev_fx_pay_in_spread__unique_key %}
Surrogate key used as unique key made by transaction_id, invoice_id and contract_id
{% enddocs %}

{% docs rev_fx_pay_in_spread__line_item_id %}
Always null once this revenue stream use the invoice itself as a source and not the invoice line item
{% enddocs %}

{% docs rev_fx_pay_in_spread__transaction_id %}
Transaction identifier coming from the payment statement/child invoices 
{% enddocs %}

{% docs rev_fx_pay_in_spread__invoice_id %}
Identifier of the payment statement/parent invoice that is the source of this revenue
{% enddocs %}

{% docs rev_fx_pay_in_spread__profile_id %}
Profile identifier linked to the invoice
{% enddocs %}

{% docs rev_fx_pay_in_spread__contract_id %}
Contract ID that is source of this revenue stream. Important to mention that 
we don't have the contract ID on payment statements/parent invoice, so we identify what are the 
fx payin spread child invoices that contributes to this revenue stream by doing payment_currency <> invoice currency
for the invoices and split the revenues between the contract ids from child invoices. More info about how 
this split works under the amount in local currency or revenue in usd fields
{% enddocs %}

{% docs rev_fx_pay_in_spread__organization_id %}
Organization ID that comes from the payment statement/parent invoice
{% enddocs %}

{% docs rev_fx_pay_in_spread__revenue_stream_id %}
Identifier of a revenue stream 
{% enddocs %}

{% docs rev_fx_pay_in_spread__currency %}
Currency from the payment statement/parent invoice id 
{% enddocs %}

{% docs rev_fx_pay_in_spread__line_item_type %}
Always null once this revenue stream use the invoice itself as a source and not the invoice line item
{% enddocs %}

{% docs rev_fx_pay_in_spread__invoice_status %}
Invoice status from the payment statement/parent invoice id. We recognize 
this revenue stream by the status processing, paid and refunded 
{% enddocs %}

{% docs rev_fx_pay_in_spread__payment_method %}
Payment method from the payment statement/parent invoice id
{% enddocs %}

{% docs rev_fx_pay_in_spread__fx_rate %}
FX Rate from the the payment statement/parent invoice id. If we don't have the fx rate 
coming from the invoice, we get it from Forex
{% enddocs %}

{% docs rev_fx_pay_in_spread__amount_in_local_currency %}
Amount of revenue coming in the currency of the invoice. Important to mention that 
we don't have the amounts split by contract ID on payment statements/parent invoice, so we identify what are the 
fx payin spread child invoices that contributes to this revenue stream by doing payment_currency <> invoice currency, 
get the ratio of each invoice/contract id and multiply that amount agains the original exchange fee.
So if we have $100 of exchange fee and one child invoice has 50% of ratio based on the weight 
of that invoice, the contract id of this child invoice will have $50 of revenue. Also the exchange fee
became the source of this revenue in 2020-09-09, before that the source was amount * coalesce(fx_risks, fx_risk, 0) * perc_attribution.
{% enddocs %}

{% docs rev_fx_pay_in_spread__revenue_in_usd %}
Here we convert the amount in local currency to USD by doing amount_in_local_currency/fx_rate. 
Important to mention that we don't have the amounts split by contract ID on payment statements/parent invoice, so we identify what are the 
fx payin spread child invoices that contributes to this revenue stream by doing payment_currency <> invoice currency, 
get the ratio of each invoice/contract id under the same payment statement/parent invoice and multiply that amount agains the original exchange fee.
So if we have $100 of exchange fee and one child invoice has 50% of ratio based on the weight 
of that invoice, the contract id of this child invoice will have $50 of revenue. Also the exchange fee
became the source of this revenue in 2020-09-09, before that the source was amount * coalesce(fx_risks, fx_risk, 0) * perc_attribution.
{% enddocs %}

{% docs rev_fx_pay_in_spread__revenue_date %}
Payment date of the invoice that produces this revenue 
{% enddocs %}

{% docs rev_fx_pay_in_spread__sales_revenue_date %}
Payment date of the invoice that produces this revenue
{% enddocs %}
