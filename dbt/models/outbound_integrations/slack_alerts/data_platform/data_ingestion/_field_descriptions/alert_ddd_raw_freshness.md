## alert_ddd_raw_freshness

{% docs alert_ddd_raw_freshness__table_name %}
The target raw table to which the presented metrics refers to.
{% enddocs %}

{% docs alert_ddd_raw_freshness__last_record_merged_at %}
The timestamp from when the last record was merged to the raw layer.
{% enddocs %}

{% docs alert_ddd_raw_freshness__last_record_merged_minutes_ago %}
The time in minutes since the last raw record merge for the given table.
{% enddocs %}

{% docs alert_ddd_raw_freshness__avg_record_merge_interval %}
The average time in minutes between the _source_ts_ms (source sysem event) and the merge timestamp.
{% enddocs %}

{% docs alert_ddd_raw_freshness__median_record_merge_interval %}
The median time in minutes between the _source_ts_ms (source sysem event) and the merge timestamp.
{% enddocs %}

{% docs alert_ddd_raw_freshness__pending_events %}
The total amount of records pending to merge in the landing layer streams.
{% enddocs %}

{% docs alert_ddd_raw_freshness__oldest_event_timestamp %}
Timestamp of _source_ts_ms for the oldest record available in the source landing stream.
{% enddocs %}

{% docs alert_ddd_raw_freshness__oldest_event_timestamp_minutes_age %}
Time in minutes of age of the oldest record available in the source landing stream.
{% enddocs %}
