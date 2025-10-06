## monthly_fintech_margin.sql

{% docs monthly_fintech_margin__cost_usd %}
sum of all fees mostly fixed within each transactional payout
{% enddocs %}

{% docs monthly_fintech_margin__margin_usd %}
fintech revenue - fintech costs for each payout 
{% enddocs %}

{% docs monthly_fintech_margin__month %}
month date. It uses withdrawal paid_at for contractor withdrawals, transaction created_at for cards, invoice paid_at for payin and receiver_created_at for intercompany
{% enddocs %}

{% docs monthly_fintech_margin__provider %}
financial provider
{% enddocs %}

{% docs monthly_fintech_margin__revenue_usd %}
transactional revenue in USD
{% enddocs %}

{% docs monthly_fintech_margin__sub_type %}
categorization of margin sub type
{% enddocs %}

{% docs monthly_fintech_margin__total_volumes_usd %}
total volume payments made out in usd
{% enddocs %}

{% docs monthly_fintech_margin__type %}
overall type of payout
{% enddocs %}

{% docs monthly_fintech_margin__fx_final_usd_amount %}
Total USD amount (final_withdrawal_amount_usd and receiver_amount_usd) for transactions with FX applied.
{% enddocs %}

{% docs monthly_fintech_margin__count_transactions %}
Number of transactions. It counts transaction_id for contractor withdrawals and Deel Cards, invoice_id for payin and intercompany_transaction_id for intercompany
{% enddocs %}

{% docs monthly_fintech_margin__is_not_paid_revenue %}
Boolean, true the invoice is not paid
{% enddocs %}

{% docs monthly_fintech_margin__monthly_fintech_margin_id %}
Surrogate key for fintech margins. Uses type, revenue_usd, count_transactions and month
{% enddocs %}
