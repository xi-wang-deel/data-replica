# int_contract_time_off_daily

{% docs int_contract_time_off_daily__unique_key %}
Unique key per row, a combination of date and contract id
{% enddocs %}

{% docs int_contract_time_off_daily__reporting_date %}
Date of activity, which is anchored between the start and end date of a contract, which is the same spine as in int_contract_activity_daily
{% enddocs %}

{% docs int_contract_time_off_daily__contract_id %}
ID of the contract
{% enddocs %}

{% docs int_contract_time_off_daily_has_time_off_activity_last_180d %}
Indicates whether there has been any time-off activity in the last 180 days for a given contract, using a rolling 90-day window
{% enddocs %}

{% docs int_contract_time_off_daily__organization_id %}
ID of the organization
{% enddocs %}

{% docs int_contract_time_off_daily__contract_type_main %}
Contract type: eor or gp
{% enddocs %}

{% docs int_contract_time_off_daily__recipient_profile_id %}
profile ID of the recipient of the time off
{% enddocs %}

{% docs int_contract_time_off_daily__rcount_time_offs_received_on_date %}
Count of time offs recieved on the date
{% enddocs %}
