## int_deposit_liabilities

{% docs int_deposit_liabilities__contract_id %}
Numerical contract D from Deel platform
{% enddocs %}

{% docs int_deposit_liabilities__contract_oid %}
Hashed ID for the contract, used on Deel Platform.
{% enddocs %}

{% docs int_deposit_liabilities__invoice_id %}
Invoice ID from deel public invoices
{% enddocs %}

{% docs int_deposit_liabilities__organization_id %}
organization id
{% enddocs %}

{% docs int_deposit_liabilities__legal_entity_id %}
legal entity id
{% enddocs %}

{% docs int_deposit_liabilities__organization_name %}
organization name
{% enddocs %}

{% docs int_deposit_liabilities__legal_entity_name %}
legal entity name
{% enddocs %}

{% docs int_deposit_liabilities__contract_name %}
Contract name
{% enddocs %}

{% docs int_deposit_liabilities__contract_status %}
Status of contract
{% enddocs %}

{% docs int_deposit_liabilities__payment_currency %}
currency that the payment was made in
{% enddocs %}

{% docs int_deposit_liabilities__payment_amount %}
transactional amount of payment
{% enddocs %}

{% docs int_deposit_liabilities__invoice_amount %}
transactional value

For Shield refunds, this amount is the `total` we get from connecting the deposit invoice to the `public.shield_deposit_refunds` table. 
If this connection is not possible, then we assume the refund amount is the invoice amount on the deposit invoice.
{% enddocs %}

{% docs int_deposit_liabilities__deposit_currency %}
Payment currency of the contract

For Shield refunds, this currency is the `currency` we get from connecting the deposit invoice to the `public.shield_deposit_refunds` table. 
If this connection is not possible, then we assume the refund currency is the invoice currency on the deposit invoice.
{% enddocs %}

{% docs int_deposit_liabilities__transaction_type %}
deposit of refund
{% enddocs %}

{% docs int_deposit_liabilities__deposit_type %}
Null for refunds.
standard or severance for EOR deposits.
standard for Shield and GP deposits.
{% enddocs %}

{% docs int_deposit_liabilities__is_contract_refunded_off_platform %}
Whether or not the contract for the given deposit/refund was refunded off platform.

We currently only evaluate if EOR contracts are refunded off platform.
Shield contracts are not refunded off platform.
GP are refunded off platform, but we have plans to refund on platform. Thus, this field is `null` for GP to indicate the flag is not definitive.
{% enddocs %}

{% docs int_deposit_liabilities__is_money_received_at_missing %}
Whether or not money received at info is null.
Note, for EOR and GP, we use money received at as transacted_date.
{% enddocs %}

{% docs int_deposit_liabilities__type %}
this will be helpful for downstream models - set to GP for all EOR related deposits and refunds
{% enddocs %}

{% docs int_deposit_liabilities__transacted_date %}
Date which is derived from money_received_at
{% enddocs %}

{% docs int_deposit_liabilities__refund_for_contract_termination_from_date %}
Date after which deposit's refunds from contract end are expected.
{% enddocs %}

{% docs int_deposit_liabilities__deposits_liability_key %}
Surrogate key generated from contract_id and invoice_id
{% enddocs %}

{% docs int_deposit_liabilities__invoice_amount_usd_todays_fx_rate %}
this field converts invoice amount to a USD amount by dividing todays USD rate for that specific currency
{% enddocs %}

{% docs int_deposit_liabilities__invoice_amount_usd_fx_2023_12 %}
this field converts invoice amount to a USD amount by dividing 2023-12-31 rate for that specific currency
{% enddocs %}

{% docs int_deposit_liabilities__invoice_amount_usd_fx_2024_03 %}
this field converts invoice amount to a USD amount by dividing 2024-03-31 rate for that specific currency
{% enddocs %}

{% docs int_deposit_liabilities__invoice_amount_usd_fx_2024_06 %}
this field converts invoice amount to a USD amount by dividing 2024-06-30 rate for that specific currency
{% enddocs %}

{% docs int_deposit_liabilities__invoice_amount_usd_fx_2024_09 %}
this field converts invoice amount to a USD amount by dividing 2024-09-30 rate for that specific currency
{% enddocs %}

{% docs int_deposit_liabilities__invoice_amount_usd_fx_2024_12 %}
this field converts invoice amount to a USD amount by dividing 2024-12-31 rate for that specific currency
{% enddocs %}

{% docs int_deposit_liabilities__todays_fx_rate %}
daily fx rate which is generated from int_forex model
{% enddocs %}

{% docs int_deposit_liabilities__fx_rate_2023_eoy %}
2023-12-31 fx rate which is generated from int_forex model
{% enddocs %}

{% docs int_deposit_liabilities__status %}
status of invoice
{% enddocs %}

{% docs int_deposit_liabilities__parent_invoice_id %}
root invoice id
{% enddocs %}

{% docs int_deposit_liabilities__parent_invoice_status %}
root invoice status
{% enddocs %}

{% docs int_deposit_liabilities__invoice_amount_usd %}
this is the amount_usd equivalent of the invoice at the date of the invoice - using paid_at date of invoicing for forex conversion rate
{% enddocs %}
