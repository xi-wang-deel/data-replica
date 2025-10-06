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

{% docs int_gp_deposit_liabilities__refund_for_contract_termination_from_date %}
Date after which deposit's refunds from contract end are expected.
{% enddocs %}

{% docs int_gp_deposit_liabilities__is_money_received_at_missing %}
Whether or not money received at info (i.e. transacted_date) is null
{% enddocs %}

{% docs int_gp_deposit_liabilities__deposit_type %}
Null for refunds.
"standard" for deposits.
This column is more useful in downstream models.
{% enddocs %}

{% docs int_gp_deposit_liabilities__status %}
status of invoice
{% enddocs %}

{% docs int_gp_deposit_liabilities__parent_invoice_id %}
root invoice id 
{% enddocs %}

{% docs int_gp_deposit_liabilities__parent_invoice_status %}
status of parent invoice
{% enddocs %}

{% docs int_gp_deposit_liabilities__transaction_type %}
type of the transaction. Can be `refund` or `deposit`
{% enddocs %}

{% docs int_gp_deposit_liabilities__invoice_conversion_date %}
Date the invoice was paid at. If not available, date the invoice was updated.
{% enddocs %}
