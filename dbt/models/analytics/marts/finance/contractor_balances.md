{% docs contractor_balances__transaction_id %}
Unique key for model
{% enddocs %}

{% docs contractor_balances__profile_id %}
Contractor profile ID
{% enddocs %}

{% docs contractor_balances__transaction_type %}
Type of the transaction, either pay-in or pay-out
{% enddocs %}

{% docs contractor_balances__transaction_currency %}
Currency of the transaction
{% enddocs %}

{% docs contractor_balances__amount_local_currency %}
Transaction amount in local currency
{% enddocs %}

{% docs contractor_balances__amount_usd %}
Transaction amount in USD
{% enddocs %}

{% docs contractor_balances__cumulative_sum_amount_local_currency %}
Cumulative sum of the balance of a contractor profile for a specific currency
{% enddocs %}

{% docs contractor_balances__cumulative_sum_amount_usd %}
Cumulative sum of USD converted transactions of a contractor profile for a specific currency
{% enddocs %}

{% docs contractor_balances__negative_local_currency_balance_occurrence_counter %}
Counter of the occurrences of a negative balance within a local currency so far
{% enddocs %}

{% docs contractor_balances__consecutively_negative_balance_in_days %}
Number of consecutive days for which the local currency balance was uninterruptedly negative
{% enddocs %}

{% docs contractor_balances__is_current_balance %}
Boolean flag that is true if it's the latest cumulative sum of the balance of the contractor for a particular local currency
{% enddocs %}

{% docs contractor_balances__is_contractor_blocked %}
Blocked contractors can't access their accounts, sign contracts, add withdrawal methods etc., and they can't withdraw their funds
{% enddocs %}

{% docs contractor_balances__created_at %}

{% enddocs %}
