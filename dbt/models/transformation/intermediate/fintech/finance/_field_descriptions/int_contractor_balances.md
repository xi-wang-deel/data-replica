## int_contractor_balances
{% docs int_contractor_balances__transaction_subtype %}
Add more granularity for the transaction type. 
Pay-out: withdrawal or deel advance
Pay-in: invoice, deel advance or deel cards
{% enddocs %}

{% docs int_contractor_balances__negative_local_currency_balance_occurrence_counter %}
Counter of the occurrences of a negative balance within a local currency so far
{% enddocs %}

{% docs int_contractor_balances__is_deel_shield %}
boolean to check if transaction is deel shield (invoice payment_method = 'internal')
{% enddocs %}

{% docs int_contractor_balances__is_early_payout_revenue %}
boolean to check if transaction is early payout revenue from fact_revenues
{% enddocs %}

{% docs int_contractor_balances__is_funding_transaction %}
boolean to check if contractor balance transaction is funding transaction 
{% enddocs %}

{% docs int_contractor_balances__is_deel_advance %}
boolean to check if transaction is deel_advance (pay-in or pay-out) 
{% enddocs %}

{% docs int_contractor_balances__is_payout_client_refund %}
boolean to check if transaction is paired with refund transaction invoice
{% enddocs %}

{% docs int_contractor_balances__is_paired_margin_model %}
boolean to check if transaction is paired with margin model
{% enddocs %}

{% docs int_contractor_balances__is_payin_contractor_refund %}
boolean to check if transaction is paired with a refund transaction.
Tracking cases where it's a cross border refund from contractor withdrawal
{% enddocs %}

{% docs int_contractor_balances__is_paired_transaction %}
boolean to check if transaction is_deel_shield or is_early_payout_revenue or is_funding_transaction or is_deel_advance or is_paired_margin_model
{% enddocs %}

{% docs int_contractor_balances__is_invoice %}
boolean to check if transaction an paired with an invoice
{% enddocs %}

{% docs int_contractor_balances__amount_diff %}
Numeric field to check if amount is consistent 
It can compare amounts for: margin models, deel cards (TMS amount), and deel advance.
{% enddocs %}

{% docs int_contractor_balances__is_amount_consistent %}
boolean to check if amount is consistent. 
It can compare amounts for: margin models, deel cards (TMS amount), and deel advance.
{% enddocs %}

{% docs int_contractor_balances__is_alviere %}
boolean to check if transaction is related to Alviere migration. 
{% enddocs %}

{% docs int_contractor_balances__is_nium_card_fee %}
boolean to check if transaction is a nium card fee recovery payout
{% enddocs %}

{% docs int_contractor_balances__is_withdrawal_status_not_paid_or_cancelled %}
boolean to check if withdrawal's status is not one of: 'paid', 'cancelled'
{% enddocs %}

{% docs int_contractor_balances__accounting_transaction_at %}
Timestamp of the accounting transaction.
For 'pay_out withdrawal' and 'payin_funding_transaction', this is the TMS date; for all other cases, it is the paid date.
{% enddocs %}


