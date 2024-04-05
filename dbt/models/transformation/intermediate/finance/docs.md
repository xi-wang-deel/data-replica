## int_eor_deposit_liabilities

{% docs int_eor_deposit_liabilities__unique_key %}
Unique primary surrogate key
{% enddocs %}

{% docs int_eor_deposit_liabilities__invoice_id %}
Invoice ID from deel public invoices
{% enddocs %}

{% docs int_eor_deposit_liabilities__contract_oid %}
contract_oid
{% enddocs %}

{% docs int_eor_deposit_liabilities__contract_id %}
contract_id from deel public contracts
{% enddocs %}

{% docs int_eor_deposit_liabilities__invoice_amount %}
transactional value
{% enddocs %}

{% docs int_eor_deposit_liabilities__deposit_currency %}
Payment currency of the contract
{% enddocs %}

{% docs int_eor_deposit_liabilities__transaction_type %}
deposit of refund
{% enddocs %}

{% docs int_eor_deposit_liabilities__type %}
this will be helpful for downstream models - set to EOR for all EOR related deposits and refunds
{% enddocs %}

{% docs int_eor_deposit_liabilities__transacted_date %}
Date which is money_received_at (deposit), and issued_at (refund)
{% enddocs %}

{% docs int_eor_deposit_liabilities__is_contract_refunded_off_platform %}
Whether or not the contract for the given deposit/refund was refunded off platform
{% enddocs %}

{% docs int_eor_deposit_liabilities__is_money_received_at_missing %}
Whether or not money received at info (i.e. transacted_date) is null
{% enddocs %}

{% docs int_eor_deposit_liabilities__deposit_type %}
Null for refunds.
"standard" or "severance".
This column is more useful in downstream models.
{% enddocs %}

## int_gp_deposit_liabilities

{% docs int_gp_deposit_liabilities__unique_key %}
Unique primary surrogate key
{% enddocs %}

{% docs int_gp_deposit_liabilities__contract_id %}
Numerical contract D from Deel platform
{% enddocs %}

{% docs int_gp_deposit_liabilities__contract_oid %}
Hashed ID for the contract, used on Deel Platform.
{% enddocs %}

{% docs int_gp_deposit_liabilities__invoice_id %}
Invoice ID from deel public invoices
{% enddocs %}

{% docs int_gp_deposit_liabilities__amount %}
transactional value
{% enddocs %}

{% docs int_gp_deposit_liabilities__currency %}
Payment currency of the contract
{% enddocs %}

{% docs int_gp_deposit_liabilities__type %}
this will be helpful for downstream models - set to GP for all EOR related deposits and refunds
{% enddocs %}

{% docs int_gp_deposit_liabilities__transacted_date %}
Date which is derived from money_received_at
{% enddocs %}

{% docs int_gp_deposit_liabilities__is_money_received_at_missing %}
Whether or not money received at info (i.e. transacted_date) is null
{% enddocs %}

{% docs int_gp_deposit_liabilities__deposit_type %}
Null for refunds.
"standard" for deposits.
This column is more useful in downstream models.
{% enddocs %}

## int_shield_deposit_liabilities

{% docs int_shield_deposit_liabilities__unique_key %}
Unique primary surrogate key
{% enddocs %}

{% docs int_shield_deposit_liabilities__contract_id %}
id of the contract
{% enddocs %}

{% docs int_shield_deposit_liabilities__contract_oid %}
Hashed ID for the contract, used on Deel Platform
{% enddocs %}

{% docs int_shield_deposit_liabilities__invoice_id %}
Invoice ID from deel public invoices
{% enddocs %}

{% docs int_shield_deposit_liabilities__invoice_amount %}
transactional value

For refunds, this amount is the `total` we get from connecting the deposit invoice to the `public.shield_deposit_refunds` table. 
If this connection is not possible, then we assume the refund amount is the invoice amount on the deposit invoice.
{% enddocs %}

{% docs int_shield_deposit_liabilities__deposit_currency %}
currency used for the transaction

For refunds, this currency is the `currency` we get from connecting the deposit invoice to the `public.shield_deposit_refunds` table. 
If this connection is not possible, then we assume the refund currency is the invoice currency on the deposit invoice.
{% enddocs %}

{% docs int_shield_deposit_liabilities__transaction_type %}
deposit of refund
{% enddocs %}

{% docs int_shield_deposit_liabilities__type %}
this will be helpful for downstream models - set to shield for all EOR related deposits and refunds
{% enddocs %}

{% docs int_shield_deposit_liabilities__transacted_date %}
Date which is derived from money_received_at
{% enddocs %}

{% docs int_shield_deposit_liabilities__organization_id %}
organization id
{% enddocs %}

{% docs int_shield_deposit_liabilities__legal_entity_id %}
legal entity id
{% enddocs %}

{% docs int_shield_deposit_liabilities__organization_name %}
organization name
{% enddocs %}

{% docs int_shield_deposit_liabilities__legal_entity_name %}
legal entity name
{% enddocs %}

{% docs int_shield_deposit_liabilities__payment_currency %}
currency that the payment was made in
{% enddocs %}

{% docs int_shield_deposit_liabilities__payment_amount %}
transactional amount of payment
{% enddocs %}

{% docs int_shield_deposit_liabilities__deposit_type %}
Null for refunds.
"standard" for deposits.
This column is more useful in downstream models.
{% enddocs %}

{% docs int_shield_deposit_liabilities__is_money_received_at_missing %}
Whether or not money received at info is null
{% enddocs %}
