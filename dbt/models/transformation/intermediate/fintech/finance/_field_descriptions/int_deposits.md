# int_deposits

{% docs int_deposits__unique_key %}
Surrogate key that uniquely identifies each deposit or refund transaction based on contract and invoice
{% enddocs %}

{% docs int_deposits__invoice_id %}
Unique identifier for the invoice related to the deposit or refund
{% enddocs %}

{% docs int_deposits__contract_id %}
Identifier of the contract related to the deposit or refund
{% enddocs %}

{% docs int_deposits__parent_invoice_id %}
Parent invoice associated with the current invoice, when applicable
{% enddocs %}

{% docs int_deposits__refund_for_invoice_id %}
Deposit invoice_id of the refund
{% enddocs %}

{% docs int_deposits__organization_id %}
Identifier for the organization responsible for the invoice
{% enddocs %}

{% docs int_deposits__recipient_legal_entity_id %}
ID of the legal entity that received the deposit or refund
{% enddocs %}

{% docs int_deposits__type %}
Type of deposit or refund (e.g. eor, gp, shield)
{% enddocs %}

{% docs int_deposits__organization_name %}
Name of the organization responsible for the invoice
{% enddocs %}

{% docs int_deposits__recipient_legal_entity_name %}
Name of the legal entity that received the deposit or refund
{% enddocs %}

{% docs int_deposits__data_source %}
Source from which the transaction was derived (e.g. hourly_report, credit_note)
{% enddocs %}

{% docs int_deposits__data_description %}
Explains the logic applied to capture deposit/refund event
{% enddocs %}

{% docs int_deposits__transaction_type %}
Classifies whether the row represents a deposit or a refund
{% enddocs %}

{% docs int_deposits__deposit_type %}
Subtype of the deposit (e.g. standard, severance, double_refund_repayment)
{% enddocs %}

{% docs int_deposits__currency %}
Currency used in the original transaction
{% enddocs %}

{% docs int_deposits__payment_currency %}
Currency in which the payment was made
{% enddocs %}

{% docs int_deposits__status %}
Status of the invoice related to the deposit or refund
{% enddocs %}

{% docs int_deposits__refund_source_deposit_status %}
Status of the refund_for_invoice_id
{% enddocs %}

{% docs int_deposits__contract_status %}
Status of the contract related to the deposit or refund
{% enddocs %}

{% docs int_deposits__amount %}
Value of the deposit or refund in the original currency
{% enddocs %}

{% docs int_deposits__amount_usd %}
Value of the deposit or refund converted to USD
{% enddocs %}

{% docs int_deposits__is_refunded_off_platform %}
Indicates whether the deposit was refunded outside of the Deel platform
{% enddocs %}

{% docs int_deposits__is_from_client_balance %}
Indicates whether the deposit transaction was done through the client balance
{% enddocs %}

{% docs int_deposits__is_matching_type %}
Boolean, True when type of deposit/refund matches contract's contract_aggregation (EOR, GP or IC)
{% enddocs %}

{% docs int_deposits__issued_at %}
Timestamp when the invoice was issued
{% enddocs %}

{% docs int_deposits__refund_for_contract_termination_from_date %}
Date after which deposit's refunds from contract end are expected
{% enddocs %}

{% docs int_deposits__paid_at %}
Timestamp when the invoice was paid
{% enddocs %}

{% docs int_deposits__accounting_transaction_at %}
Date used in NS for the posting date
{% enddocs %}
