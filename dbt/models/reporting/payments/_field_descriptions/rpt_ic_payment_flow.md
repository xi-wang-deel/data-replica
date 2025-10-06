# rpt_ic_payment_flow

{% docs rpt_ic_payment_flow__payin_transaction_id %}
This is the transaction_id of the payment for the child invoice
{% enddocs %}

{% docs rpt_ic_payment_flow__invoice_id %}
Invoice ID of the child invoice 
{% enddocs %}

{% docs rpt_ic_payment_flow__payout_transaction_id %}
This is the transaction_id of a payment out of the balance. This could be related to a withdrawal, advance, or cards money movement. 
NOTE: 
- We only fill this when we have an exact value amount moved within 7 days of the pay-in 
- We assume that because of the timing and identical value, that the payout has 100% coverage of the payin. 
- There is possibilties that the exact funds 'paid out' are part of a remaining balance
{% enddocs %}

{% docs rpt_ic_payment_flow__auto_withdrawal_id %}
If there are auto-withdrawals set up for the IC, we recognize the id which is associated to that automated money movement.
{% enddocs %}

{% docs rpt_ic_payment_flow__payout_advance_id %}
If there is an advance id associated with the transaction, we list the ID. Not expected to always be filled.
{% enddocs %}

{% docs rpt_ic_payment_flow__payout_card_id %}
If there is an card id associated with the transaction, we list the ID. Not expected to always be filled.
{% enddocs %}

{% docs rpt_ic_payment_flow__unique_key %}
Surrogate key comprized of invoice_id and pay-in transaction_id
{% enddocs %}