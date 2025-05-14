# int_mobility_process_stage_duration

{% docs int_deel_mobility__process_stage_duration__process_id %}
Unique ID for the process
{% enddocs %}

{% docs int_deel_mobility__process_stage_duration__is_last_stage %}
if the current stage means it is the last in the process
{% enddocs %}

{% docs int_deel_mobility__process_stage_duration__minutes_in_status %}
how many minutes has the process been in this status
{% enddocs %}

{% docs int_deel_mobility__process_stage_duration__next_status %}
what is the status that followed the current one
{% enddocs %}

{% docs int_deel_mobility__process_stage_duration__process_state_duration_id %}
unique ID for the record
{% enddocs %}

{% docs int_deel_mobility__process_stage_duration__next_status_updated_at %}
timestamp for when the process changed status
{% enddocs %}

{% docs int_deel_mobility__process_stage_duration__is_sla_breached %}
Boolean for the process stage not being completed inside the sla range
{% enddocs %}

{% docs int_deel_mobility__process_stage_duration__processing_agent_name %}
The name of the agent responsible for processing the current stage.
{% enddocs %}
