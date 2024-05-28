
# rpt_currency_balance_daily

{% docs rpt_currency_balance_daily__currency_balance_daily_id %}
Unique key for model
{% enddocs %}

{% docs rpt_currency_balance_daily__currency %}
The name of the currency
{% enddocs %}

{% docs rpt_currency_balance_daily__days_interest_currency %}
The number of days in year for daily interest rate calculation. Depends on the currency: if currency == GBP, HKD, ILS or ZAR then 365 else 360 days
{% enddocs %}

{% docs rpt_currency_balance_daily__notional_credit_base_rate %}
JPM daily interest rate for credit balances
{% enddocs %}

{% docs rpt_currency_balance_daily__eod_net_position_usd %}
Net amount of incoming and outgoing transactions in USD
{% enddocs %}

{% docs rpt_currency_balance_daily__eod_balance_usd %}
Closing EOD balance in USD
{% enddocs %}

{% docs rpt_currency_balance_daily__projected_interest_revenue_usd %}
Net daily notional pool interest earned
{% enddocs %}

{% docs rpt_currency_balance_daily__balance_date %}
Balance reference date
{% enddocs %}
