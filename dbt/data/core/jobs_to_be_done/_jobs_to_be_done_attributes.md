## jobs_to_be_done_attributes

{% docs jobs_to_be_done_attributes__job_name %}
Primary key for the table and unique identifier for a specific 'job to be done'.
{% enddocs %}

{% docs jobs_to_be_done_attributes__start_event %}
The tracking event that marks the beginning of the user journey for this job.
{% enddocs %}

{% docs jobs_to_be_done_attributes__end_event %}
The tracking event that marks the successful completion of the user journey for this job.
{% enddocs %}

{% docs jobs_to_be_done_attributes__time_limit_minutes %}
The expected maximum time in minutes for a user to complete the job.
{% enddocs %}

{% docs jobs_to_be_done_attributes__vertical %}
The business vertical or product area to which this job belongs.
{% enddocs %}

{% docs jobs_to_be_done_attributes__team %}
The internal team responsible for or associated with this job.
{% enddocs %}

{% docs jobs_to_be_done_attributes__start_event_property_name %}
The specific property name to filter the start event on (e.g., 'payment_method').
{% enddocs %}

{% docs jobs_to_be_done_attributes__start_event_property_values %}
Comma-separated list of valid values for the start event property that qualify for this job.
{% enddocs %}

{% docs jobs_to_be_done_attributes__end_event_property_name %}
The specific property name to filter the end event on.
{% enddocs %}

{% docs jobs_to_be_done_attributes__end_event_property_values %}
Comma-separated list of valid values for the end event property that qualify for job completion.
{% enddocs %}

