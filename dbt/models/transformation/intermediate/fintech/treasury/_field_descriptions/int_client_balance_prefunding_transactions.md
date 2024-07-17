# int_client_balance_prefunding_transactions

{% docs int_client_balance_prefunding_transactions__balance_lc %}
Pre-funding balance in local currency
It sum all pre-funding and negative client_balance_transactions.
It will never be zero, the minimum balance is 0
{% enddocs %}

{% docs int_client_balance_prefunding_transactions__balance_usd %}
Pre-funding balance in USD
{% enddocs %}

{% docs int_client_balance_prefunding_transactions__is_eod_balance %}
Boolean, last client_balance_transactions for each date | organization_id | currency
{% enddocs %}