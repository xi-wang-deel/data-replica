# int_payment_transactions_breakdown

{% docs int_payment_transactions_breakdown__amount_allocated_to_balance_usd %}
Total amount allocated to the balance from payment transactions
{% enddocs %}

{% docs int_payment_transactions_breakdown__amount_allocated_to_ps_usd %}
Total amount allocated to the PS from payment transactions
{% enddocs %}

{% docs int_payment_transactions_breakdown__amount_refunded_usd %}
Total amount refunded from payment transactions
{% enddocs %}

{% docs int_payment_transactions_breakdown__amount_to_be_allocated_usd %}
Total amount to be allocated, as it hasn't been allocated yet, from payment transactions
{% enddocs %}

{% docs int_payment_transactions_breakdown__delta %}
Difference between transactions_amount_usd and amount_allocated_to_ps_usd, amount_allocated_to_balance_usd, amount_refunded_usd and amount_to_be_allocated_usd 
{% enddocs %}

{% docs int_payment_transactions_breakdown__invoices_in_payment_transaction %}
Array containing the invoices that are paid for in a transaction, aggregated and coming from int_payments_transaction_allocations
{% enddocs %}

{% docs int_payment_transactions_breakdown__is_not_fully_allocated %}
Flags if a transaction is not fully allocated. Meaning the allocation status in stg_deel_admin__payments_transaction_info is 'PARTIALLY_ALLOCATED', 'UNALLOCATED' or null
{% enddocs %}

{% docs int_payment_transactions_breakdown__not_fully_allocated_amount_to_ps_usd %}
Amount not fully allocated to the PS, using the is_not_fully_allocated flag
{% enddocs %}

{% docs int_payment_transactions_breakdown__not_fully_allocated_amount_usd %}
Amount not fully allocated, using the is_not_fully_allocated flag
{% enddocs %}

{% docs int_payment_transactions_breakdown__transactions_amount_usd %}
Total transactions amount, in USD
{% enddocs %}