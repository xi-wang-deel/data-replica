# rpt_dbc_expiry_events_yearly

{% docs rpt_dbc_expiry_events_yearly__expired_paid_in_period %}
The credits expiring that have an expiry date of prepaid_credit_valid_to.
{% enddocs %}

{% docs rpt_dbc_expiry_events_yearly__expired_paid_in_period_to_date %}
Cumulative sum of expired_paid_in_period to-date.
{% enddocs %}

{% docs rpt_dbc_expiry_events_yearly__elected_to_rollover_time_limit_reached %}
The credits which were rolled over exactly 1 year before the prepaid_credit_valid_to.
{% enddocs %}

{% docs rpt_dbc_expiry_events_yearly__credits_used_in_past_12m %}
All fee consumption from 1 year ago to the prepaid_credit_valid_to date.
{% enddocs %}

{% docs rpt_dbc_expiry_events_yearly__expired_elected_to_rollover %}
If `credits_used_in_past_12m` is less than `elected_to_rollover_time_limit_reached`, then the credits have expired.
{% enddocs %}

{% docs rpt_dbc_expiry_events_yearly__total_expiry %}
The sum of `expired_paid_in_period` and `expired_elected_to_rollover`.
{% enddocs %}