# int_mobility_process_stage_duration

{% docs int_mobility_process_stage_duration__process_id %}
Generic ID through which this model can belong to multiple other models (Polymorphism). This is also the unique ID of the process.
{% enddocs %}

{% docs int_mobility_process_stage_duration__process_state_duration_id %}
Unique ID for the record.
{% enddocs %}

{% docs int_mobility_process_stage_duration__process_status_id %}
Unique ID for the record.
{% enddocs %}

{% docs int_mobility_process_stage_duration__is_last_stage %}
A boolean indicating if the current stage is the last in the process.
{% enddocs %}

{% docs int_mobility_process_stage_duration__is_sla_breached %}
A boolean indicating if the process stage was not completed within the SLA range.
{% enddocs %}

{% docs int_mobility_process_stage_duration__is_stage_completed %}
A boolean indicating if the process stage has been completed.
{% enddocs %}

{% docs int_mobility_process_stage_duration__minutes_in_status %}
The number of minutes the process has been in the current status.
{% enddocs %}

{% docs int_mobility_process_stage_duration__next_status %}
The name of the status that followed the current one.
{% enddocs %}

{% docs int_mobility_process_stage_duration__process_status_name %}
The name of the process status.
{% enddocs %}

{% docs int_mobility_process_stage_duration__process_status_order %}
The order of the process status.
{% enddocs %}

{% docs int_mobility_process_stage_duration__processing_agent_name %}
The name of the agent responsible for processing the current stage.
{% enddocs %}

{% docs int_mobility_process_stage_duration__sla_days %}
The number of days the agent has to complete the process.
{% enddocs %}

{% docs int_mobility_process_stage_duration__created_at %}
Timestamp when the activity event was created.
{% enddocs %}

{% docs int_mobility_process_stage_duration__due_date %}
The date the process should be delivered.
{% enddocs %}

{% docs int_mobility_process_stage_duration__next_status_updated_at %}
Timestamp for when the process changed status.
{% enddocs %}

{% docs int_mobility_process_stage_duration__sla_due_date %}
The date by which the SLA must be met.
{% enddocs %}