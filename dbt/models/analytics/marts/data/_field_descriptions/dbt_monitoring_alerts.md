# dbt_monitoring_alerts

{% docs dbt_monitoring_alerts__run_date %}
The date the model that had a run-time anomaly
{% enddocs %}

{% docs dbt_monitoring_alerts__avg_execution_time_secs %}
The mean run-time of the day
{% enddocs %}

{% docs dbt_monitoring_alerts__avg_execution_time_secs_last_14d %}
Mean daily runtime for the 14 preceding days
{% enddocs %}

{% docs dbt_monitoring_alerts__stddev_execution_time_secs_last_14d %}
Standard Deviation for the preceding 14 days
{% enddocs %}

{% docs dbt_monitoring_alerts__daily_diff_secs %}
The difference between runtime on the day vs the previous 14
{% enddocs %}

{% docs dbt_monitoring_alerts__daily_diff_stddevs %}
The difference between runtime on the day vs the previous 14
{% enddocs %}
