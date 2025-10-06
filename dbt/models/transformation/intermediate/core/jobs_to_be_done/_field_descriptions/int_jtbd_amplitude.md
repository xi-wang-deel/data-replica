# int_jtbd_amplitude

{% docs int_jtbd_amplitude__unique_key %}
Primary key for the table, uniquely identifying a single attempt by a user to complete a specific job. Made of job title, start_time and user_uuid.
{% enddocs %}

{% docs int_jtbd_amplitude__user_uuid %}
The unique identifier for the user performing the job.
{% enddocs %}

{% docs int_jtbd_amplitude__start_time %}
The timestamp marking the beginning of the user's attempt to complete the job.
{% enddocs %}

{% docs int_jtbd_amplitude__reporting_date %}
The date portion of the start time, used for daily aggregation and reporting.
{% enddocs %}

{% docs int_jtbd_amplitude__end_time %}
The timestamp marking the successful completion of the job. This field is null if the job was not completed within the defined time limit.
{% enddocs %}

{% docs int_jtbd_amplitude__time_seconds_to_completion %}
The total time in seconds it took for the user to complete the job, measured from start_time to end_time.
{% enddocs %}

{% docs int_jtbd_amplitude__time_minutes_to_completion %}
The total time in minutes it took for the user to complete the job, measured from start_time to end_time.
{% enddocs %}

{% docs int_jtbd_amplitude__is_completed %}
A boolean flag that is true if the job was successfully completed and false otherwise.
{% enddocs %}
