# int_netsuite_reconciliation_contractor_balance

{% docs int_netsuite_reconciliation_contractor_balance__unique_key %}
Unique key surrogate of profile and balance_date.
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_balance__profile_id %}
Profile ID
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_balance__balance_date %}
Balance date
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_balance__platform_balance_usd %}
Balance from platform in USD. Sum of all balances from different currencies.
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_balance__ns_balance_usd %}
Balance from Netsuite in USD.
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_balance__diff_usd %}
USD diff
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_balance__abs_diff_usd %}
Abs. USD diff
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_balance__ns_daily_transaction_amount_usd %}
Netsuite daily transaction in USD
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_balance__platform_daily_transaction_amount_usd %}
Platform daily transaction in USD
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_balance__is_amount_consistent %}
Boolean indicating if the amount is consistent (abs_diff <= 15)
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_balance__is_month_last_day_or_now %}
Boolean indicating this date is the last day of the month.
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_balance__is_contractor_blocked %}
Boolean indicating if the contractor is blocked.
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_balance__source %}
Indicates from which source we have balance for this date
{% enddocs %}