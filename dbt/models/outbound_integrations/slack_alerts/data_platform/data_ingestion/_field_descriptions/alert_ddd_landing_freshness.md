## alert_ddd_landing_freshness

{% docs alert_ddd_landing_freshness__table_name %}
The target landing table to which the presented metrics refers to.
{% enddocs %}

{% docs alert_ddd_landing_freshness__event_date %}
The event date aggregate by hour when the event has been processed.
{% enddocs %}

{% docs alert_ddd_landing_freshness__event_time %}
The time notation for event_date.
{% enddocs %}

{% docs alert_ddd_landing_freshness__event_week_day %}
The name of the week day on which the events occurred. Format: Mon, Tue, Wed, etc.
{% enddocs %}

{% docs alert_ddd_landing_freshness__event_month_week %}
The week of the month on which the event has occurred. E.g. 1,2,3,4 and 5.
{% enddocs %}

{% docs alert_ddd_landing_freshness__total_hourly_events %}
Total hourly events for the dimensions presented above.
{% enddocs %}

{% docs alert_ddd_landing_freshness__median_hourly_events %}
Median hourly events for the dimensions presented above.
{% enddocs %}

{% docs alert_ddd_landing_freshness__percentage_of_missing_records %}
Difference in percentage between Total hourly events and Median hourly events, higher values means more negative.
{% enddocs %}
