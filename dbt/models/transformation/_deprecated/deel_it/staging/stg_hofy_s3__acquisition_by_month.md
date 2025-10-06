{% docs stg_hofy_s3__date_month %}
The calendar month in which the metric value was achieved. This is attributed to each metric events. E.g. when we count SQLs in january, we count the number of opportuntities that converted to SQLs in january, NOT the number of opportunities initially created in january that eventually converted to SQLs in later months.
{% enddocs %}

{% docs stg_hofy_s3__metric_name %}
The attribution report is stored in long form, so we have a row for each value of each metric. This column holds the label for the metric name.
{% enddocs %}

{% docs stg_hofy_s3__metric_value %}
The attribution report is stored in long form, so we have a row for each value of each metric. This column holds the value for the metric outputs itself.
{% enddocs %}
