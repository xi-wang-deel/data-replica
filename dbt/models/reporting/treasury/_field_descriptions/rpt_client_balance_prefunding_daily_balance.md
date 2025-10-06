# rpt_client_balance_prefunding_daily_balance

{% docs rpt_client_balance_prefunding_daily_balance__prefunding_balance_id %}
PK, Balance Date | Organization ID | Currency
{% enddocs %}

{% docs rpt_client_balance_prefunding_daily_balance__balance_eod_usd %}
Pre-funding balance in USD
It sum all pre-funding and negative client_balance_transactions.
It will never be zero, the minimum balance is 0
{% enddocs %}

{% docs rpt_client_balance_prefunding_daily_balance__balance_date %}
Balance date
{% enddocs %}

{% docs rpt_client_balance_prefunding_daily_balance__projected_interest_revenue_usd %}
Net daily notional pool interest earned
{% enddocs %}

{% docs rpt_client_balance_prefunding_daily_balance__ratio_days_currency %}
Number of days in the year that earn interest in Notional pool account
{% enddocs %}
