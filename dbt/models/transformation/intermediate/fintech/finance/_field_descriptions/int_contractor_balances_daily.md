## int_contractor_balances_daily

{% docs int_contractor_balances_daily__contractor_balances_daily_id %}
Unique key for model
{% enddocs %}

{% docs int_contractor_balances_daily__profile_id %}
Contractor profile ID
{% enddocs %}

{% docs int_contractor_balances_daily__currency %}
Transaction currency
{% enddocs %}

{% docs int_contractor_balances_daily__contract_contractor_type %}
Identifies if the contract has both profile and contract as IC
{% enddocs %}

{% docs int_contractor_balances_daily__count_balance_days_type %}
Classify the daily balance in negative 30+ days, negative 0-29 days, positive 30+ days, positive 0-29 day, and zero
{% enddocs %}

{% docs int_contractor_balances_daily__balance_eod_usd %}
Contractor balance usd at the end of day
{% enddocs %}

{% docs int_contractor_balances_daily__balance_eod_lc %}
Contractor balance lc at the end of day
{% enddocs %}

{% docs int_contractor_balances_daily__deel_balance_eod_usd %}
Considering only transactions that are deel's liability (is_subledger = false)
Contractor balance usd at the end of day
{% enddocs %}

{% docs int_contractor_balances_daily__deel_balance_eod_lc %}
Considering only transactions that are deel's liability (is_subledger = false)
Contractor balance lc at the end of day
{% enddocs %}

{% docs int_contractor_balances_daily__count_positives_balance_days %}
Number of days with positive balances from the first positive balance
{% enddocs %}

{% docs int_contractor_balances_daily__count_negative_balance_days %}
Number of days with negative balances from the first negative balance
{% enddocs %}

{% docs int_contractor_balances_daily__is_last_day_month %}
boolean, true if balance_date is last day of month
{% enddocs %}

{% docs int_contractor_balances_daily__balance_date %}
Balance reference date
{% enddocs %}
