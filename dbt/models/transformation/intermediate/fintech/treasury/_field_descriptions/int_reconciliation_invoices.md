## int_reconciliation_invoices

{% docs int_reconciliation_invoices__transaction_amount %}
Shows the transaction amount, multiplied by -1 if the transaction is outgoing
{% enddocs %}

{% docs int_reconciliation_invoices__transaction_usd_amount %}
Shows the transaction USD amount, multiplied by -1 if the transaction is outgoing
{% enddocs %}

{% docs int_reconciliation_invoices__transactions_fees_usd %}
Financial transaction fee in usd
{% enddocs %}

{% docs int_reconciliation_invoices__invoice_currency %}
Currency from fact_invoices
{% enddocs %}

{% docs int_reconciliation_invoices__is_currency_consistent %}
Checks if transaction_currency == invoice_currency
{% enddocs %}

{% docs int_reconciliation_invoices__transaction_currency %}
Financial transaction currency applied to bank transaction.
{% enddocs %}

{% docs int_reconciliation_invoices__reconciliation_approach %}
Flags if source of Invoice <> Financial Transaction relationship is from tms or the platform allocation tool
{% enddocs %}

{% docs int_reconciliation_invoices__transaction_created_at %}
Financial transaction created_at
{% enddocs %}
