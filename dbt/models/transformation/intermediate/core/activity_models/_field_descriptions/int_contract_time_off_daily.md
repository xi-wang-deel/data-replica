{% docs int_contract_time_off_daily__has_time_off_activity_last_90d %}
Indicates whether there has been any time-off activity in the last 90 days for a given contract, using a rolling 90-day window
{% enddocs %}

{% docs int_contract_time_off_daily__reporting_date %}
Date of activity, which is anchored between the start and end date of a contract, which is the same spine as in int_contract_activity_daily
{% enddocs %}

{% docs int_contract_time_off_daily__unique_key %}
Unique key per row, a combination of date and contract id
{% enddocs %}
