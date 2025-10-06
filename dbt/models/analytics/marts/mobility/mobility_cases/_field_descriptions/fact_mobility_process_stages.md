# fact_mobility_process_stages

{% docs fact_mobility_process_stages__process_stage_id %}
Unique ID for the record, generated from the process ID and process status name.  
Ensures one row per process + status combination.
{% enddocs %}

{% docs fact_mobility_process_stages__stage_start_date %}
Timestamp of the first time the process entered this status, based on the earliest of `created_at` or `updated_at`.
{% enddocs %}

{% docs fact_mobility_process_stages__stage_completion_date %}
Timestamp of when the process moved out of this status, based on the latest `next_status_updated_at`.
May be null if the process is currently in this status.
{% enddocs %}

{% docs fact_mobility_process_stages__stage_completed %}
Boolean flag indicating whether the stage was exited (i.e., moved to another stage).
{% enddocs %}

{% docs fact_mobility_process_stages__minutes_in_status_percentile %}
Percentile minutes to complete the process stage for that month
{% enddocs %}