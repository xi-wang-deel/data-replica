# int_client_payment_statements_breakdown

{% docs int_client_payment_statements_breakdown__is_ps_not_fully_reconciled %}
Flags if the payment statement is not fully reconciled, by checking the status. If it's not `FULLY RECONCILED` or is null, we consider it not fully reconciled.
{% enddocs %}

{% docs int_client_payment_statements_breakdown__payment_adjustment_amount_usd %}
Adjustment amount included in the PS, in USD
{% enddocs %}

{% docs int_client_payment_statements_breakdown__payment_amount_due_usd %}
Due amount included in the PS, in USD
{% enddocs %}

{% docs int_client_payment_statements_breakdown__payment_amount_usd %}
Toal payment amount included in the PS, in USD
{% enddocs %}

{% docs int_client_payment_statements_breakdown__payment_transactions_agg %}
Array with all the transactions related to the payment statement, obtained from int_payments_transaction_allocations
{% enddocs %}

{% docs int_client_payment_statements_breakdown__unallocated_amount_usd %}
Unallocated amount included to the PS, in USD
{% enddocs %}