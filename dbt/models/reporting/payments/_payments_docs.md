# rpt_pending_revenue_forecast

{% docs rpt_pending_revenue_forecast__month %}
Month of revenue
{% enddocs %}

{% docs rpt_pending_revenue_forecast__high_confidence_pending_revenue_amount %}
How much revenue we're still expecting to be paid with high probability (because these clients paid in last 2 months)
{% enddocs %}

{% docs rpt_pending_revenue_forecast__paid_revenue_amount %}
Revenue that was actually paid from Contractor fees category
{% enddocs %}

# rpt_unrealized_vs_realized_revenue_monthly

{% docs rpt_unrealized_vs_realized_revenue_monthly__unique_key %}
Unique key
{% enddocs %}

{% docs rpt_unrealized_vs_realized_revenue_monthly__month %}
Month of revenue
{% enddocs %}

{% docs rpt_unrealized_vs_realized_revenue_monthly__organization_id %}
Org id
{% enddocs %}

{% docs rpt_unrealized_vs_realized_revenue_monthly__category %}
Confidence category of the revenue being paid in the future.
{% enddocs %}

{% docs rpt_unrealized_vs_realized_revenue_monthly__revenue_category %}
Revenue stream category
{% enddocs %}

{% docs rpt_unrealized_vs_realized_revenue_monthly__pending_revenue_amount %}
How much revenue we're still expecting to be paid
{% enddocs %}

{% docs rpt_unrealized_vs_realized_revenue_monthly__paid_revenue_amount %}
Revenue that was actually paid from Contractor fees category
{% enddocs %}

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
