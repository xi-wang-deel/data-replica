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

{% docs int_eor_deposit_liabilities__refund_for_contract_termination_from_date %}
Date after which deposit's refunds from contract end are expected.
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

{% docs int_eor_deposit_liabilities__status %}
status of invoice
{% enddocs %}

{% docs int_eor_deposit_liabilities__parent_invoice_status %}
status of parent invoice
{% enddocs %}
